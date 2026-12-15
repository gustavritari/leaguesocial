# League Social

League Social är en social applikation riktad mot spelare av
League of Legends. Applikationen låter användare skapa inlägg,
diskutera genom kommentarer, gilla inlägg och skapa vänskapsrelationer
med andra användare.

Användare kan även välja sin favorit-champion, som visas på deras
profil tillsammans med championens namn, titel och profilbild.

Projektet består av en Flutter-klient och en Flask-baserad backend
med en SQL-databas.

---

## Funktioner

Applikationen innehåller bland annat:

- Registrering och inloggning
- JWT-baserad autentisering
- Skapa och ta bort inlägg
- Kommentera inlägg
- Ta bort egna kommentarer
- Ägaren av ett inlägg kan moderera kommentarer på sitt inlägg
- Gilla och ta bort likes från inlägg
- Socialt flöde med egna och vänners inlägg
- Användarprofiler
- Favorit-champion
- Skicka och ta emot vänförfrågningar
- Acceptera och neka vänförfrågningar
- Återkalla skickade vänförfrågningar
- Ta bort vänner
- Light och dark mode
- Anpassade layouter för portrait och landscape
- Navigation med go_router

---

## Projektstruktur

Projektet består av två huvudsakliga delar:

### Backend

Backend är implementerad i Python med Flask och SQLAlchemy.

Backend ansvarar bland annat för:

- Autentisering
- Användare
- Inlägg
- Kommentarer
- Likes
- Vänskapsrelationer
- Profildata
- Kommunikation med databasen

### Flutter-klient
```bash
flutter run -d chrome --web-renderer html
```
Flutter-klienten innehåller applikationens användargränssnitt.

Koden är uppdelad i:

- `screens/` - applikationens olika skärmar
- `services/` - kommunikation med backend och datahantering
- `widgets/` - återanvändbara UI-komponenter


### Champion-data

Information och bilder för league of legends champions lagras lokalt
Under flutterprojektets assets-mapp
---

# Installation

## Förutsättningar

För att köra projektet krävs:

- Python 3
- pip
- Flutter SDK
- Google Chrome för körning av webbversionen
- Installation av alla python-bibliotek kan göras genom "pip install -r requirements.txt"

### Environment variabler
Skapa en `.env` fil i samma mapp som `app.py`

Filen bör innehålla:
JWT_SECRET_KEY=your_secret_key

Kontrollera Flutter-installationen med:
---
## Tester
Tester finns tillgängligt på python-koden samt 2 widgetar på flutter.

### Python
```bash
Kör: pytest --cov=app
```
### Flutter

Kör: 
```bash
flutter test
```
---

## Responsiv design
Applikationen stödjer både portrait- och landscape-mode.

Samt stödjer de även light och dark mode anpassat efter enhetensinställningar

---

## Säkerhet
Lösenord lagras inte med klartext utan hashas med bcrypt.

Efter lyckad inloggning används JWT för att autentisera efterföljande requests till servern.
Servern kontrollerar även användarens behörighet innan skyddade operationer genomförs. Exempelvis
borttagning av inlägg/kommentarer.

---

## Författare
Gustav Ritari
Projekt utvecklat för kursen TDDD80 vid Linköpings universitet

```bash
flutter doctor

