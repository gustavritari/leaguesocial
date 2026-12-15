import requests
import time

base_address = "http://127.0.0.1:5000/"


def print_response(name, response):
    try:
        body = response.json()
    except Exception:
        body = response.text
    print(name, response.status_code, body)


def auth_header(token):
    return {"Authorization": f"Bearer {token}"}


def get_json(response):
    try:
        return response.json()
    except Exception:
        print("Could not parse JSON:", response.text)
        raise


# ------------------------------------------------------------
# Register users
# ------------------------------------------------------------
user1 = {"nickname": "lackii", "password": "password123"}
user2 = {"nickname": "roffe", "password": "password123"}

create_user1 = requests.post(f"{base_address}/users/register", json=user1)
create_user2 = requests.post(f"{base_address}/users/register", json=user2)

print_response("create_user1:", create_user1)
print_response("create_user2:", create_user2)

user1_id = get_json(create_user1)["id"]
user2_id = get_json(create_user2)["id"]


# ------------------------------------------------------------
# Login
# ------------------------------------------------------------
login_user1 = requests.post(f"{base_address}/users/login", json=user1)
login_user2 = requests.post(f"{base_address}/users/login", json=user2)

print_response("login_user1:", login_user1)
print_response("login_user2:", login_user2)

token1 = get_json(login_user1)["access_token"]
token2 = get_json(login_user2)["access_token"]

headers1 = auth_header(token1)
headers2 = auth_header(token2)


# ------------------------------------------------------------
# Auth tests
# ------------------------------------------------------------
bad_login = requests.post(
    f"{base_address}/users/login",
    json={"nickname": "lackii", "password": "wrong"}
)
print_response("bad_login_should_401:", bad_login)

no_token_post = requests.post(
    f"{base_address}/users/{user1_id}/posts",
    json={"body": "Should not work"}
)
print_response("no_token_post_should_401:", no_token_post)

get_user2_as_user1 = requests.get(
    f"{base_address}/users/get",
    json={"user_id": user2_id},
    headers=headers1
)
print_response("get_user2_as_user1_should_401:", get_user2_as_user1)

get_user2_as_user2 = requests.get(
    f"{base_address}/users/get",
    json={"user_id": user2_id},
    headers=headers2
)
print_response("get_user2_as_user2:", get_user2_as_user2)


# ------------------------------------------------------------
# Posts
# ------------------------------------------------------------
by_post1 = requests.post(
    f"{base_address}/users/{user1_id}/posts",
    json={"body": "Livet på en pinne <3"},
    headers=headers1
)
print_response("by_post1:", by_post1)

time.sleep(1)

by_post2 = requests.post(
    f"{base_address}/users/{user1_id}/posts",
    json={"body": "Nånting nånting..."},
    headers=headers1
)
print_response("by_post2:", by_post2)

post1_id = get_json(by_post1)["id"]

post_as_wrong_user = requests.post(
    f"{base_address}/users/{user1_id}/posts",
    json={"body": "Should not work"},
    headers=headers2
)
print_response("post_as_wrong_user_should_401:", post_as_wrong_user)

get_posts_user1 = requests.get(
    f"{base_address}/users/{user1_id}/posts",
    headers=headers1
)
print_response("get_posts_user1:", get_posts_user1)


# ------------------------------------------------------------
# Comments
# ------------------------------------------------------------
comment1 = requests.post(
    f"{base_address}/posts/{post1_id}/comments",
    json={"body": "Du är så poetisk!"},
    headers=headers2
)
print_response("comment1:", comment1)

comment_without_token = requests.post(
    f"{base_address}/posts/{post1_id}/comments",
    json={"body": "Should not work"}
)
print_response("comment_without_token_should_401:", comment_without_token)


# ------------------------------------------------------------
# Likes
# ------------------------------------------------------------
like_by_user2 = requests.post(
    f"{base_address}/posts/{post1_id}/like",
    json={},
    headers=headers2
)
print_response("like_by_user2:", like_by_user2)

like_by_user1 = requests.post(
    f"{base_address}/posts/{post1_id}/like",
    json={},
    headers=headers1
)
print_response("like_by_user1:", like_by_user1)

posts_after_likes = requests.get(
    f"{base_address}/users/{user1_id}/posts",
    headers=headers1
)
print_response("posts_after_likes:", posts_after_likes)


# ------------------------------------------------------------
# Friend request
# ------------------------------------------------------------
send_req = requests.post(
    f"{base_address}/users/{user1_id}/friends/requests",
    json={"target_user_id": user2_id},
    headers=headers1
)
print_response("send_req:", send_req)

send_req_wrong_user = requests.post(
    f"{base_address}/users/{user1_id}/friends/requests",
    json={"target_user_id": user2_id},
    headers=headers2
)
print_response("send_req_wrong_user_should_401:", send_req_wrong_user)

send_req_dup = requests.post(
    f"{base_address}/users/{user1_id}/friends/requests",
    json={"target_user_id": user2_id},
    headers=headers1
)
print_response("send_req_dup_should_400:", send_req_dup)

send_req_missing_body = requests.post(
    f"{base_address}/users/{user1_id}/friends/requests",
    json={},
    headers=headers1
)
print_response("send_req_missing_body_should_400:", send_req_missing_body)

send_req_missing_target = requests.post(
    f"{base_address}/users/{user1_id}/friends/requests",
    json={"target_user_id": 999999},
    headers=headers1
)
print_response("send_req_missing_target_should_404:", send_req_missing_target)


# ------------------------------------------------------------
# Pending friend requests
# ------------------------------------------------------------
pending_user2 = requests.get(
    f"{base_address}/users/{user2_id}/friends/requests",
    headers=headers2
)
print_response("pending_user2:", pending_user2)

pending_user2_as_user1 = requests.get(
    f"{base_address}/users/{user2_id}/friends/requests",
    headers=headers1
)
print_response("pending_user2_as_user1_should_401:", pending_user2_as_user1)


# ------------------------------------------------------------
# Accept friend request
# ------------------------------------------------------------
accept_req = requests.post(
    f"{base_address}/users/{user2_id}/friends/requests/{user1_id}/accept",
    json={},
    headers=headers2
)
print_response("accept_req:", accept_req)

accept_req_wrong_user = requests.post(
    f"{base_address}/users/{user2_id}/friends/requests/{user1_id}/accept",
    json={},
    headers=headers1
)
print_response("accept_req_wrong_user_should_401:", accept_req_wrong_user)

accept_req_again = requests.post(
    f"{base_address}/users/{user2_id}/friends/requests/{user1_id}/accept",
    json={},
    headers=headers2
)
print_response("accept_req_again_should_400:", accept_req_again)


# ------------------------------------------------------------
# Friends list
# ------------------------------------------------------------
friends_user1 = requests.get(
    f"{base_address}/users/{user1_id}/friends",
    headers=headers1
)
print_response("friends_user1:", friends_user1)

friends_user2 = requests.get(
    f"{base_address}/users/{user2_id}/friends",
    headers=headers2
)
print_response("friends_user2:", friends_user2)

friends_user2_as_user1 = requests.get(
    f"{base_address}/users/{user2_id}/friends",
    headers=headers1
)
print_response("friends_user2_as_user1_should_401:", friends_user2_as_user1)


# ------------------------------------------------------------
# Friends feed
# ------------------------------------------------------------
feed_user2 = requests.get(
    f"{base_address}/users/{user2_id}/friends/feed",
    headers=headers2
)
print_response("feed_user2:", feed_user2)

feed_user1 = requests.get(
    f"{base_address}/users/{user1_id}/friends/feed",
    headers=headers1
)
print_response("feed_user1:", feed_user1)


# ------------------------------------------------------------
# Terminate friendship
# ------------------------------------------------------------
terminate = requests.delete(
    f"{base_address}/users/{user1_id}/friends/{user2_id}",
    headers=headers1
)
print_response("terminate:", terminate)

terminate_again = requests.delete(
    f"{base_address}/users/{user1_id}/friends/{user2_id}",
    headers=headers1
)
print_response("terminate_again_should_400:", terminate_again)


# ------------------------------------------------------------
# Logout / blocklisted token
# ------------------------------------------------------------
logout_user1 = requests.post(
    f"{base_address}/users/logout",
    headers=headers1
)
print_response("logout_user1:", logout_user1)

after_logout = requests.get(
    f"{base_address}/users/{user1_id}/friends",
    headers=headers1
)
print_response("after_logout_should_401:", after_logout)

user2_still_logged_in = requests.get(
    f"{base_address}/users/{user2_id}/friends",
    headers=headers2
)
print_response("user2_still_logged_in:", user2_still_logged_in)


# ------------------------------------------------------------
# Multiple devices
# ------------------------------------------------------------
login_user2_second = requests.post(
    f"{base_address}/users/login",
    json=user2
)
print_response("login_user2_second:", login_user2_second)

token2_second = get_json(login_user2_second)["access_token"]
headers2_second = auth_header(token2_second)

user2_first_token = requests.get(
    f"{base_address}/users/{user2_id}/friends",
    headers=headers2
)
print_response("user2_first_token_valid:", user2_first_token)

user2_second_token = requests.get(
    f"{base_address}/users/{user2_id}/friends",
    headers=headers2_second
)
print_response("user2_second_token_valid:", user2_second_token)

logout_user2_second = requests.post(
    f"{base_address}/users/logout",
    headers=headers2_second
)
print_response("logout_user2_second:", logout_user2_second)

second_token_after_logout = requests.get(
    f"{base_address}/users/{user2_id}/friends",
    headers=headers2_second
)
print_response("second_token_after_logout_should_401:", second_token_after_logout)

first_token_after_second_logout = requests.get(
    f"{base_address}/users/{user2_id}/friends",
    headers=headers2
)
print_response("first_token_after_second_logout_should_still_work:", first_token_after_second_logout)