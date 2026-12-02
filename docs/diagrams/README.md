# BalaghJo: System Diagrams (GP2)

Full-resolution versions of the diagrams in the GP2 report. Click any image to open it at full size.

- [System architecture](#system-architecture)
- [Use case diagrams (F4 to F7)](#use-case-diagrams)
- [Class diagrams](#class-diagrams)

---

## System architecture

The system follows a Layered (Multitier) Architecture. The Flutter citizen app and admin web dashboard call a Node.js + Express API over HTTPS. Requests pass through routes, security middleware and controllers. Shared services handle notifications and announcement audiences. Data is stored in MongoDB Atlas, and Cloudinary, Firebase Cloud Messaging and map services provide photo storage, push delivery and maps.

![System architecture](architecture.png)

---

## Use case diagrams

### F4 Real-Time Status Tracking

![F4 use case diagram](use-case-f4.png)

### F5 Admin Dashboard

![F5 use case diagram](use-case-f5.png)

### F6 Push Notifications

![F6 use case diagram](use-case-f6.png)

### F7 Map View

![F7 use case diagram](use-case-f7.png)

---

## Class diagrams

### Back end

The Mongoose models (User, Report, Notification, Announcement, PushLog, Counter), their embedded documents (RefreshToken, StatusEntry, Audience), and the services that create notifications, deliver push messages and resolve announcement audiences.

![Back-end class diagram](class-backend.png)

### Front end: state and API

AuthState and LocaleState notify the screens of changes (Observer pattern). The API clients all send requests through the ApiClient singleton, which attaches the access token and renews expired sessions.

![Front-end state and API class diagram](class-frontend-state-api.png)

### Front end: data models

The data classes the app builds from the server's JSON responses: reports and their status history, users, notifications, announcements and dashboard statistics.

![Front-end data models class diagram](class-frontend-models.png)

### Front end: identifier validation

Sign-in input is checked with the Strategy pattern. The phone strategy applies the Jordanian mobile rule (077, 078 or 079 followed by seven digits).

![Front-end identifier validation class diagram](class-frontend-identifier-validation.png)
