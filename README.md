# League Social

League Social is a social application aimed at League of Legends
players. The application allows users to create posts, participate
in discussions through comments, like posts, and establish friendships
with other users.

Users can also select their favourite champion, which is displayed
on their profile alongside the champion's name, title, and profile image.

The project consists of a Flutter client and a Flask-based backend
with an SQL database.

---

## Features

The application includes the following features:

- User registration and login
- JWT-based authentication
- Create and delete posts
- Comment on posts
- Delete own comments
- Post owners can moderate comments on their posts
- Like and unlike posts
- Social feed containing posts from users and their friends
- User profiles
- Favourite champion selection
- Send and receive friend requests
- Accept and decline friend requests
- Withdraw sent friend requests
- Remove friends
- Light and dark mode
- Adaptive layouts for portrait and landscape orientations
- Navigation using go_router

---

## Project Structure

The project consists of two main components:

### Backend

The backend is implemented in Python using Flask and SQLAlchemy.

The backend is responsible for:

- Authentication
- User management
- Posts
- Comments
- Likes
- Friendships
- Profile data
- Database communication

### Flutter Client

```bash
flutter run -d chrome
```

The Flutter client contains the application's user interface.

The code is organised into:

- `screens/` - the application's different screens
- `services/` - backend communication and data management
- `widgets/` - reusable UI components

### Champion Data

Information and images for League of Legends champions are stored
locally in the Flutter project's assets directory.

---

## Installation

### Prerequisites

The following are required to run the project:

- Python 3
- pip
- Flutter SDK
- Google Chrome for running the web version

All required Python libraries can be installed using:

```bash
pip install -r requirements.txt
```

### Environment Variables

Create a `.env` file in the same directory as `app.py`.

The file should contain:

```env
JWT_SECRET_KEY=your_secret_key
```

Verify your Flutter installation using:

```bash
flutter doctor
```

---

## Testing

Tests are available for the Python backend and two Flutter widgets.

### Python

Run:

```bash
pytest --cov=app
```

### Flutter

Run:

```bash
flutter test
```

---

## Responsive Design

The application supports both portrait and landscape orientations.

It also supports light and dark mode, adapting to the device's
system settings.

---

## Security

Passwords are not stored in plain text but are hashed using bcrypt.

After a successful login, JWT is used to authenticate subsequent
requests to the server.

The server also verifies the user's permissions before performing
protected operations, such as deleting posts or comments.

---

## Author

Gustav Ritari

Project developed for the TDDD80 course at Linköping University.
