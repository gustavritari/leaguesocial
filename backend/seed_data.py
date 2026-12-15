import requests
import random
import time

base_address = "http://127.0.0.1:5000"


def login(user):
    response = requests.post(
        f"{base_address}/users/login",
        json=user
    )

    return response.json()["access_token"]


def auth(token):
    return {
        "Authorization": f"Bearer {token}"
    }


# ------------------------------------------------------------
# Users
# ------------------------------------------------------------

users = [
    {"nickname": "lackii", "password": "password123"},
    {"nickname": "roffe", "password": "password123"},
    {"nickname": "yasuoMain", "password": "password123"},
    {"nickname": "fakerFan99", "password": "password123"},
    {"nickname": "junglegap", "password": "password123"},
    {"nickname": "teemoEnjoyer", "password": "password123"},
]

user_ids = []
headers = {}

print("Creating users...")

for user in users:

    r = requests.post(
        f"{base_address}/users/register",
        json=user
    )

    try:
        user_id = r.json()["id"]
        user_ids.append(user_id)

        token = login(user)
        headers[user["nickname"]] = auth(token)

        print(f"Created {user['nickname']}")

    except:
        print(f"{user['nickname']} probably already exists")


# ------------------------------------------------------------
# League posts
# ------------------------------------------------------------

posts = [
    "Just got Diamond after being hardstuck for 2 years",
    "Top lane is mental warfare",
    "Yasuo players are either gods or 0/12",
    "Jungle diff every game",
    "What champion should I one-trick?",
    "New patch completely destroyed my build",
    "Anyone else miss old League?",
    "Teemo is peak game design",
    "ADC feels impossible right now",
    "I just lost LP because my cat stepped on my keyboard"
]

post_ids = []

print("\nCreating posts...")

for i in range(len(users)):

    nickname = users[i]["nickname"]

    for _ in range(random.randint(2,4)):

        body = random.choice(posts)

        r = requests.post(
            f"{base_address}/users/{i+1}/posts",
            json={"body": body},
            headers=headers[nickname]
        )

        try:
            post_id = r.json()["id"]
            post_ids.append(post_id)

            print(f"{nickname}: {body}")

        except:
            pass

        time.sleep(0.2)


# ------------------------------------------------------------
# Comments
# ------------------------------------------------------------

comments = [
    "Massive skill issue",
    "Completely agree",
    "Actually true",
    "No way bro",
    "This is why I quit jungle",
    "Based take",
    "Average League experience",
]

print("\nCreating comments...")

for post in post_ids:

    user = random.choice(users)

    requests.post(
        f"{base_address}/posts/{post}/comments",
        json={
            "body": random.choice(comments)
        },
        headers=headers[user["nickname"]]
    )


# ------------------------------------------------------------
# Likes
# ------------------------------------------------------------

print("\nAdding likes...")

for post in post_ids:

    for _ in range(random.randint(1,4)):

        user = random.choice(users)

        requests.post(
            f"{base_address}/posts/{post}/like",
            json={},
            headers=headers[user["nickname"]]
        )


# ------------------------------------------------------------
# Friend requests
# ------------------------------------------------------------

print("\nCreating friendships...")

try:
    requests.post(
        f"{base_address}/users/1/friends/requests",
        json={"target_user_id":2},
        headers=headers["lackii"]
    )

    requests.post(
        f"{base_address}/users/2/friends/requests/1/accept",
        json={},
        headers=headers["roffe"]
    )
except:
    pass
requests.post(
    f"{base_address}/users/1/friends/requests",
    json={"target_user_id":3},
    headers=headers["lackii"]
)

requests.post(
    f"{base_address}/users/3/friends/requests/1/accept",
    json={},
    headers=headers["yasuoMain"]
)

print("\nFinished seeding database")