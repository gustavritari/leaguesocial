#importering
from flask import Flask
from flask import jsonify
from flask import request
from flask_sqlalchemy import SQLAlchemy
from sqlalchemy import UniqueConstraint, CheckConstraint
from flask_jwt_extended import create_access_token
from flask_jwt_extended import get_jwt
from flask_jwt_extended import jwt_required
from flask_jwt_extended import JWTManager
from flask_jwt_extended import get_jwt_identity
from datetime import datetime
from datetime import timedelta
from datetime import timezone
from flask_bcrypt import Bcrypt
from dotenv import load_dotenv
from functools import wraps
from flask_cors import CORS
import os
app = Flask(__name__)
CORS(
    app,
    resources={r"/*": {"origins": "*"}},
    supports_credentials=True,
    allow_headers=["Content-Type", "Authorization"],
    methods=["GET", "POST", "PUT", "DELETE", "OPTIONS"]
)
load_dotenv()

#Kryptering
app.config["JWT_SECRET_KEY"] = os.environ.get("JWT_SECRET_KEY")
app.config["JWT_ACCESS_TOKEN_EXPIRES"] = timedelta(hours=1)
jwt = JWTManager(app)
bcrypt = Bcrypt(app)

"""
Antingen hostas på azure eller lokalt, jag kör lokalt när jag provar min kod
"""
if "AZURE_POSTGRESQL_CONNECTIONSTRING" in os.environ:
    conn = os.environ["AZURE_POSTGRESQL_CONNECTIONSTRING"]
    values = dict(x.split("=") for x in conn.split(' '))
    user = values['user']
    host = values['host']
    database = values['dbname']
    password = values['password']

    db_uri = f'postgresql+psycopg2://{user}:{password}@{host}/{database}'
    app.config['SQLALCHEMY_DATABASE_URI'] = db_uri

else:  # when running locally: use sqlite
    db_path = os.path.join(os.path.dirname(__file__), 'app.db')
    db_uri = f'sqlite:///{db_path}'

    app.config['SQLALCHEMY_DATABASE_URI'] = db_uri
    debug_flag = True

db = SQLAlchemy(app)

#skapa databas, se till att ta bort alla tables innan de återskapas för att förhindra dubletter
#Om databasen skulle hostas online skulle detta självfallet ändras så att inte alla information försvinner.
def create_database():

    with app.app_context():
        db.drop_all()
        db.create_all()

#tabell för likes på inlägg
post_likes = db.Table('post_likes',
                      db.Column('user_id', db.Integer, db.ForeignKey('user.id'), primary_key=True),
                      db.Column('post_id', db.Integer, db.ForeignKey('post.id'), primary_key=True))

class Friendship(db.Model):

    """
    Vänskaps-klassen hanterar vänskaper mellan två users
    Vänskapsfunktioner för att omvandla en instans till dictionary finns.
    Finns även hjälp funktioner för att söka upp, skicka, acceptera, neka och avsluta vänskaper
    """
    id = db.Column(db.Integer, primary_key=True)
    requester_id = db.Column(db.Integer, db.ForeignKey('user.id'), nullable=False)
    addressee_id = db.Column(db.Integer, db.ForeignKey('user.id'), nullable=False)

    #pending, accepted, declined, blocked
    status = db.Column(db.String(20), nullable=False, default="pending")

    created_at = db.Column(db.DateTime, default=datetime.utcnow, nullable=False)
    responded_at = db.Column(db.DateTime, nullable=True)

    __table_args__ = (
        # prevent duplicates in same direction
        UniqueConstraint("requester_id", "addressee_id", name="uq_friendship_pair"),
        # prevent self-friend requests
        CheckConstraint("requester_id != addressee_id", name="ck_no_self_friendship"),
    )

    def to_dict(self):
        return {"id" : self.id, "requester_id" : self.requester_id, "addressee_id" : self.addressee_id, "status" : self.status}

    @staticmethod
    def get_friendship_between(user_a_id: int, user_b_id: int):
        return Friendship.query.filter(
            db.or_(
                db.and_(Friendship.requester_id==user_a_id, Friendship.addressee_id==user_b_id),
                db.and_(Friendship.requester_id==user_b_id, Friendship.addressee_id==user_a_id),
            )
        ).first()

    @staticmethod
    def send_friend_req(requester_id: int, addressee_id: int):
        if requester_id == addressee_id:
            return None, "Cannot friend yourself"

        existing = Friendship.get_friendship_between(requester_id, addressee_id)
        if existing:
            return None, f"Friendship already exists with status = {existing.status}"

        fr = Friendship(
            requester_id=requester_id,
            addressee_id=addressee_id,
            status="pending"
        )

        db.session.add(fr)
        db.session.commit()
        return fr, None

    @staticmethod
    def accept_request(addressee_id: int, requester_id: int):
        fr = Friendship.query.filter_by(requester_id=requester_id, addressee_id=addressee_id, status = "pending").first()

        if not fr:
            return None, "No pending request found"

        fr.status = "accepted"
        fr.responded_at = datetime.utcnow()
        db.session.commit()
        return fr, None

    @staticmethod
    def decline_request(requester_id: int, addressee_id: int):

        fr = Friendship.query.filter_by(
            requester_id=requester_id,
            addressee_id=addressee_id,
            status = "pending"
        ).first()

        if not fr:
            return None, "No pending request found"

        #deletes the row instead of changing the status, this makes it so a user can send a new request to the addressee just in case
        db.session.delete(fr)
        db.session.commit()
        return True, None

    @staticmethod
    def terminate_friendship(user_a_id: int, user_b_id: int):
        """
        Function to unfriend/terminate a friendship between 2 users, either side has the power to do this individually
        """
        fr = Friendship.get_friendship_between(user_a_id, user_b_id)

        if not fr:
            return None, "No friendship found"

        if fr.status != "accepted":
            return False, f"Cannot terminate friendship with status={fr.status}"

        db.session.delete(fr)
        db.session.commit()
        return True, None


class User(db.Model):
    """
    Klass för användare. Innehåller relationships för inlägg man gillar, vänförfrågningar åt båda håll.
    Hjälp funktioner finns för, vänner, har gillat (inlägg), gilla, ta bort gilla och omvandling till dictionary.
    """
    id = db.Column(db.Integer, primary_key=True)
    nickname = db.Column(db.String(20),unique=True, nullable=False)
    password_hash = db.Column(db.String(128), nullable=False)
    favourite_champion = db.Column(db.String(50),nullable=True)

    posts = db.relationship('Post', backref='author', lazy=True, cascade="all, delete-orphan")
    comments = db.relationship("Comment", backref="author", lazy=True, cascade="all, delete-orphan")

    liked_posts = db.relationship(
        "Post",
        secondary=post_likes,
        backref=db.backref("liked_by", lazy="dynamic"),
        lazy="dynamic"
    )

    # Outgoing requests
    outgoing_friendships = db.relationship(
        "Friendship",
        foreign_keys="Friendship.requester_id",
        backref="requester",
        cascade="all, delete-orphan",
        lazy=True,
    )

    # Incoming requests
    incoming_friendships = db.relationship(
        "Friendship",
        foreign_keys="Friendship.addressee_id",
        backref="addressee",
        cascade="all, delete-orphan",
        lazy=True,
    )

    def friends(self):
        """Return list of Users that have an accepted friendship with this user."""
        accepted_out = (
            Friendship.query
            .filter_by(requester_id=self.id, status="accepted")
            .all()
        )
        accepted_in = (
            Friendship.query
            .filter_by(addressee_id=self.id, status="accepted")
            .all()
        )

        # outgoing
        out_users = [f.addressee for f in accepted_out]
        # incoming
        in_users = [f.requester for f in accepted_in]
        return out_users + in_users

    def has_liked(self,post) -> bool:
        return self.liked_posts.filter(post_likes.c.post_id == post.id).count() > 0

    def like(self, post):
        if not self.has_liked(post):
            self.liked_posts.append(post)

    def unlike(self,post):
        if self.has_liked(post):
            self.liked_posts.remove(post)


    def to_dict(self):
        result = {}
        result['id'] = self.id
        result['nickname'] = self.nickname
        result['favourite_champion'] = self.favourite_champion
        return result

class Post(db.Model):
    """
    Klass för inlägg, finns en relation för kommentarer på inlägget.
    Hjälpfunktion finns för omvandling till dictionary.
    """
    id = db.Column(db.Integer, primary_key=True)
    body = db.Column(db.String(280), nullable=False)
    created_at = db.Column(db.DateTime, default=datetime.utcnow, nullable=False)

    user_id = db.Column(db.Integer, db.ForeignKey("user.id"), nullable=False)

    comments = db.relationship("Comment", backref="post", lazy=True, cascade="all, delete-orphan")

    def to_dict(self):

        #Försök identifiera den inloggade användaren så responsen kan inkludera om användaren har gillat inlägget
        current_user_id = None

        try:
            current_user_id = int(get_jwt_identity())
        except (RuntimeError, TypeError, ValueError):
            pass

        current_user = None

        if current_user_id:
            current_user = User.query.get(
                current_user_id
            )

        result = {
            "id": self.id,
            "body": self.body,
            "user_id": self.user_id,
            "nickname": self.author.nickname,
            "created_at": self.created_at,
            "comments": [],
            "like_count": self.liked_by.count(),

            "liked_by_me":
                current_user.has_liked(self)
                if current_user
                else False
        }

        for comment in self.comments:
            result["comments"].append(
                comment.display_comment()
            )

        return result

class Comment(db.Model):
    """
    Klass för kommentarer.
    Kommentarer måste vara kopplade till ett inlägg och user.
    Hjälpfunktion finns för omvandling till dictionary,
    samt display av kommentar används för att undvika onödig information till klient
    """
    id = db.Column(db.Integer, primary_key=True)
    body = db.Column(db.String(280), nullable=False)
    created_at = db.Column(db.DateTime, default=datetime.utcnow, nullable=False)

    user_id = db.Column(db.Integer, db.ForeignKey("user.id"), nullable=False)

    post_id = db.Column(db.Integer, db.ForeignKey("post.id"), nullable=False)

    def to_dict(self):
        result = {"id": self.id, "body": self.body, "user_id": self.user_id, "post_id": self.post_id}
        return result

    def display_comment(self):
        return {
            "id":self.id,
            "body": self.body,
            "from": self.author.nickname,
            "user_id": self.user_id
        }

class TokenBlocklist(db.Model):
    """
    Lagrar spärrade JWT-tokens.
    """
    id = db.Column(db.Integer, primary_key=True)
    jti = db.Column(db.String(36), nullable=False, unique=True)
    created_at = db.Column(
        db.DateTime,
        default=datetime.utcnow,
        nullable=False
    )
    expires_at = db.Column(
        db.DateTime,
        nullable=False,
        index=True
    )

@jwt.token_in_blocklist_loader
def check_if_token_revoked(jwt_header, jwt_payload):
    jti = jwt_payload["jti"]
    token = TokenBlocklist.query.filter_by(jti=jti).first()
    return token is not None

def cleanup_expired_tokens():
    TokenBlocklist.query.filter(
        TokenBlocklist.expires_at <= datetime.utcnow()
    ).delete()

def login_required(fn):
    @wraps(fn)
    @jwt_required()
    def wrapper(*args, **kwargs):
        return fn(*args, **kwargs)
    return wrapper

def authorize_user(user_id):
    current_user_id = int(get_jwt_identity())

    if current_user_id != user_id:
        return False

    return True

def validate_body(data):
    if not isinstance(data, dict):
        return None, "Invalid JSON data"

    body = data.get("body")

    if not isinstance(body, str) or not body.strip():
        return None, "Body cannot be empty"

    if len(body) > 280:
        return None, "Body cannot exceed 280 characters"

    return body, None

create_database()

@app.route("/users/register", methods=['POST'])
def register():
    """
    registreringsskärm, krypterar även lösenordet
    """
    data = request.get_json()
    nickname = data['nickname']
    password = data['password']

    if not isinstance(nickname, str) or not nickname.strip():
        return jsonify({"error": "Valid nickname required"}), 400

    if not isinstance(password, str) or not password:
        return jsonify({"error": "Valid password required"}), 400

    if len(nickname) > 20:
        return jsonify({"error": "Nickname too long"}), 400
    
    if User.query.filter_by(nickname=nickname).first():
        return jsonify({"error": "nickname already exists"}), 409

    password_hash = bcrypt.generate_password_hash(password).decode("utf-8")
    new_user = User(nickname=nickname, password_hash=password_hash)
    db.session.add(new_user)
    db.session.commit()

    return jsonify(new_user.to_dict()), 200


@app.route("/users/login", methods=["POST"])
def login():
    """
    inloggningsskärm, skapar en token och kollar password genom krypteringen.
    """
    data = request.get_json()

    nickname = data.get("nickname")
    password = data.get("password")

    user = User.query.filter_by(nickname=nickname).first()

    if not user or not bcrypt.check_password_hash(user.password_hash, password):
        return jsonify({"error": "bad username or password"}), 401

    access_token = create_access_token(identity=str(user.id))

    return jsonify({
        "access_token": access_token,
        "user": user.to_dict()
    }), 200

@app.route("/users/get", methods=["GET"])
@login_required
def get_user():
    """
    Hämta inloggad användare
    """
    user_id = int(get_jwt_identity())

    req_user = User.query.filter_by(id=user_id).first()

    if not req_user:
        return jsonify({"error": "User not found"}), 404

    return jsonify(req_user.to_dict()), 200

@app.route("/users/<int:user_id>", methods=["GET"])
@login_required
def get_profile(user_id):
    """
    Hämta användare av specifikt id
    """
    user = User.query.filter_by(
        id=user_id
    ).first()

    if not user:
        return jsonify({
            "error":"User not found"
        }),404

    return jsonify({
        "id": user.id,
        "nickname": user.nickname,
        "friend_count": len(user.friends()),
        "post_count": len(user.posts),
        "favourite_champion": user.favourite_champion
    }),200

@app.route("/users/<int:user_id>/posts", methods=["POST"])
@login_required
def new_post(user_id):
    """
    Skapa nytt inlägg som inloggad användare
    """
    if not authorize_user(user_id):
        return jsonify({"error": "unauthorized"}), 401

    data = request.get_json()
    body, err = validate_body(data)

    if err:
        return jsonify({"error": err}), 400
    post_author = User.query.filter_by(id=user_id).first()

    if not post_author:
        return jsonify({"error": "User not found"}), 404

    uploaded_post = Post(body=body, author=post_author)

    db.session.add(uploaded_post)
    db.session.commit()

    return jsonify(uploaded_post.to_dict()), 200

@app.route("/users/<int:user_id>/favorite-champion", methods=["PUT"])
@login_required
def set_favorite_champion(user_id):
    """
    Sätt favorit karaktär i spelet
    """
    if not authorize_user(user_id):
        return jsonify({"error": "unauthorized"}), 401

    user = User.query.filter_by(id=user_id).first()

    if not user:
        return jsonify({"error": "User not found"}), 404

    data = request.get_json()

    champion = data.get("champion")

    if not champion:
        return jsonify({
            "error": "champion required"
        }), 400

    user.favourite_champion = champion

    db.session.commit()

    return jsonify({
        "favourite_champion": champion
    }), 200

@app.route("/users/<int:user_id>/posts", methods=['GET'])
@login_required
def get_posts_from_user(user_id):
    """
    Hämta en användares alla inlägg
    """
    posts = (
        Post.query
        .filter_by(user_id=user_id)
        .order_by(Post.created_at.desc())
        .all()
    )
    return jsonify([curpost.to_dict() for curpost in posts]), 200

@app.route("/posts/<int:post_id>", methods=["GET"])
@login_required
def get_single_post(post_id):
    """
    Hämta ett visst inlägg
    """
    post = Post.query.filter_by(id=post_id).first()

    if not post:
        return jsonify({"error": "Post not found"}), 404

    return jsonify(post.to_dict()), 200

@app.route("/posts/<int:post_id>/comments", methods=["POST"])
@login_required
def comment_on_post(post_id):
    """
    Skapa kommentar på inlägg som inloggad användare
    """
    current_user_id = int(get_jwt_identity())
    data = request.get_json()
    body, err = validate_body(data)

    if err:
        return jsonify({"error": err}), 400

    post = Post.query.filter_by(id=post_id).first()
    user = User.query.filter_by(id=current_user_id).first()

    if not post:
        return jsonify({"error": "Post not found"}), 404

    if not user:
        return jsonify({"error": "User not found"}), 404

    comment = Comment(body=body, author=user, post=post)

    db.session.add(comment)
    db.session.commit()

    return jsonify(comment.to_dict()), 200

@app.route("/comments/<int:comment_id>", methods=["DELETE"])
@login_required
def delete_comment(comment_id):
    """
    Tag bort en kommentar, du måste äga kommentar alternativt inlägg
    """
    current_user_id = int(get_jwt_identity())

    comment = Comment.query.filter_by(id=comment_id).first()

    if not comment:
        return jsonify({"error": "Comment not found"}), 404

    post = Post.query.filter_by(id=comment.post_id).first()

    if not post:
        return jsonify({"error": "Post not found"}), 404

    is_comment_owner = comment.user_id == current_user_id
    is_post_owner = post.user_id == current_user_id

    if not is_comment_owner and not is_post_owner:
        return jsonify({"error": "unauthorized"}), 401

    db.session.delete(comment)
    db.session.commit()

    return jsonify({"message": "Comment deleted"}), 200

@app.route("/posts/<int:post_id>", methods=["DELETE"])
@login_required
def delete_post(post_id):
    """
    Tag bort inlägg, måste vara inloggad som ägare
    """
    current_user_id = int(get_jwt_identity())

    post = Post.query.filter_by(id=post_id).first()

    if not post:
        return jsonify({"error": "Post not found"}), 404

    if post.user_id != current_user_id:
        return jsonify({"error": "unauthorized"}), 401

    db.session.delete(post)
    db.session.commit()

    return jsonify({"message": "Post deleted"}), 200

@app.route("/posts/<int:post_id>/like", methods=["POST"])
@login_required
def like_post(post_id):
    """
    Gilla inlägg
    """
    current_user_id = int(get_jwt_identity())

    user = User.query.filter_by(id=current_user_id).first()
    post = Post.query.filter_by(id=post_id).first()

    if not user:
        return jsonify({"error": "User not found"}), 404

    if not post:
        return jsonify({"error": "Post not found"}), 404

    if user.has_liked(post):
        user.unlike(post)
        liked = False
    else:
        user.like(post)
        liked = True

    db.session.commit()

    return jsonify({
        "liked": liked,
        "post_id": post_id,
        "user_id": current_user_id,
        "like_count": post.liked_by.count()
    }), 200

@app.route("/users/<int:id>/friends/requests/outgoing", methods=["GET"])
@login_required
def get_outgoing_friend_requests(id):
    """
    Hämta utgående vänförfrågningar (ägare är sändare)
    """
    if not authorize_user(id):
        return jsonify({"error": "unauthorized"}), 401

    pending = Friendship.query.filter_by(
        requester_id=id,
        status="pending"
    ).all()

    return jsonify([
        {
            "addressee": User.query.filter_by(id=fr.addressee_id).first().to_dict(),
            "created_at": fr.created_at
        }
        for fr in pending
    ]), 200

@app.route("/users/<int:id>/friends/requests/<int:addressee_id>/cancel", methods=["DELETE"])
@login_required
def cancel_friend_request(id, addressee_id):
    """
    Möjlighet att ångra vänförfrågning
    """
    if not authorize_user(id):
        return jsonify({"error": "unauthorized"}), 401

    fr = Friendship.query.filter_by(
        requester_id=id,
        addressee_id=addressee_id,
        status="pending"
    ).first()

    if not fr:
        return jsonify({"error": "No pending request found"}), 404

    db.session.delete(fr)
    db.session.commit()

    return jsonify({"message": "Friend request cancelled"}), 200

@app.route("/users/<int:id>/friends/requests", methods=["POST"])
@login_required
def send_friend_request(id):
    """
    Skicka vänförfrågning
    """
    if not authorize_user(id):
        return jsonify({"error": "unauthorized"}), 401

    data = request.get_json()
    target_user_id = data.get("target_user_id")

    if target_user_id is None:
        return jsonify({"error": "target_user_id is required"}), 400

    requester = User.query.filter_by(id=id).first()
    target = User.query.filter_by(id=target_user_id).first()

    if requester is None or target is None:
        return jsonify({"error": "User not found"}), 404

    fr, err = Friendship.send_friend_req(requester.id, target.id)

    if err:
        return jsonify({"error": err}), 400

    return jsonify({
        "message": "Friend request sent",
        "requester_id": fr.requester_id,
        "addressee_id": fr.addressee_id,
        "status": fr.status,
        "created_at": fr.created_at
    }), 200

@app.route("/users/logout", methods=["POST"])
@login_required
def logout():
    """
    Utloggning
    """
    token = get_jwt()
    jti = token["jti"]

    expires_at = datetime.fromtimestamp(
        token["exp"],
        tz=timezone.utc
    ).replace(tzinfo=None)

    cleanup_expired_tokens()

    blocked_token = TokenBlocklist(
        jti=jti,
        expires_at=expires_at
    )

    db.session.add(blocked_token)
    db.session.commit()

    return jsonify({"message": "logged out"}), 200

@app.route("/users/<int:id>/friends/requests", methods=["GET"])
@login_required
def get_friend_request_list(id):
    """
    Hämtar inkommande vänförfrågningar
    """
    if not authorize_user(id):
        return jsonify({"error": "unauthorized"}), 401

    user = User.query.filter_by(id=id).first()

    if not user:
        return jsonify({"error": "User not found"}), 404

    pending = Friendship.query.filter_by(addressee_id=id, status="pending").all()

    return jsonify([
        {
            "requester": User.query.filter_by(id=fr.requester_id).first().to_dict(),
            "created_at": fr.created_at
        }
        for fr in pending
    ]), 200
@app.route("/users/<int:id>/friends/requests/<int:requester_id>/accept", methods=["POST"])
@login_required
def accept_friend_request(id, requester_id):
    """
    Accepterar en vänförfrågning
    """
    if not authorize_user(id):
        return jsonify({"error": "unauthorized"}), 401

    addressee = User.query.filter_by(id=id).first()
    requester = User.query.filter_by(id=requester_id).first()

    if not addressee or not requester:
        return jsonify({"error": "User not found"}), 404

    fr, err = Friendship.accept_request(addressee.id, requester.id)

    if err:
        return jsonify({"error": err}), 400

    return jsonify({
        "message": "Friend request accepted",
        "requester_id": requester.id,
        "addressee_id": addressee.id,
        "status": fr.status,
        "responded_at": fr.responded_at
    }), 200

@app.route("/users/search", methods=["GET"])
@login_required
def search_user():
    """
    Sök efter användare
    """
    nickname = request.args.get("nickname")

    if not nickname:
        return jsonify({"error": "nickname required"}), 400

    user = User.query.filter_by(nickname=nickname).first()

    if not user:
        return jsonify({"error": "User not found"}), 404

    return jsonify(user.to_dict()), 200

@app.route("/users/<int:id>/friends/requests/<int:requester_id>", methods=["DELETE"])
@login_required
def decline_friend_request(id, requester_id):
    """
    Neka en inkommande vänförfrågan
    """
    if not authorize_user(id):
        return jsonify({"error": "unauthorized"}), 401

    addressee = User.query.filter_by(id=id).first()
    requester = User.query.filter_by(id=requester_id).first()

    if not addressee or not requester:
        return jsonify({"error": "User not found"}), 404

    ok, err = Friendship.decline_request(requester.id, addressee.id)

    if err:
        return jsonify({"error": err}), 400

    return jsonify({"message": "Friend request declined"}), 200

@app.route("/users/<int:id>/friends", methods=["GET"])
@login_required
def get_friends_list(id):
    """
    Hämtar alla vänskaper åt ägare
    """
    if not authorize_user(id):
        return jsonify({"error": "unauthorized"}), 401

    user = User.query.filter_by(id=id).first()

    if not user:
        return jsonify({"error": "User not found"}), 404

    friends = user.friends()
    unique = {u.id: u for u in friends}.values()

    return jsonify([u.to_dict() for u in unique]), 200

@app.route("/users/<int:id>/friends/<int:friend_id>", methods=["DELETE"])
@login_required
def terminate_friendship(id, friend_id):
    """
    Terminera vänskap
    """
    if not authorize_user(id):
        return jsonify({"error": "unauthorized"}), 401

    user = User.query.filter_by(id=id).first()
    friend = User.query.filter_by(id=friend_id).first()

    if not user or not friend:
        return jsonify({"error": "User not found"}), 404

    ok, err = Friendship.terminate_friendship(id, friend_id)

    if err:
        return jsonify({"error": err}), 400

    return jsonify({"message": "Friendship terminated"}), 200

@app.route("/users/<int:id>/friends/feed", methods=["GET"])
@login_required
def friends_feed(id):
    """
    Hämta inlägg från alla vänner
    """
    if not authorize_user(id):
        return jsonify({"error": "unauthorized"}), 401

    user = User.query.filter_by(id=id).first()

    if not user:
        return jsonify({"error": "User not found"}), 404

    friend_ids = [friend.id for friend in user.friends()]
    feed_user_ids = friend_ids + [user.id]

    posts = (
        Post.query
        .filter(Post.user_id.in_(feed_user_ids))
        .order_by(Post.created_at.desc())
        .all()
    )

    return jsonify([post.to_dict() for post in posts]), 200

if __name__ == "__main__":
    app.run(host="127.0.0.1", port=5000, debug=True)