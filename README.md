# Laundry Reservation App

A full-stack mobile laundry reservation system developed with Flutter, Node.js, Express.js, PostgreSQL, and Docker.

## Features

- User registration and login
- Student reservation panel
- Admin management panel
- Washing and drying machine management
- Machine fault status management
- Time-slot based reservation system
- Reservation conflict prevention
- Daily reservation limit control
- Admin reservation monitoring
- Reservation cancellation
- Dockerized backend and PostgreSQL setup

## Tech Stack

- Flutter
- Dart
- Node.js
- Express.js
- PostgreSQL
- Docker
- Docker Compose

## Running Backend with Docker

Make sure Docker Desktop is running.

Command:

docker compose up --build

Backend runs on:

http://localhost:5000

## Flutter API Configuration

The Flutter app communicates with the backend using:

static const String baseUrl = 'http://127.0.0.1:5000';

## API Endpoints

Auth:

POST /api/auth/register  
POST /api/auth/login

Machines:

GET /api/machines  
POST /api/machines  
PUT /api/machines/:id/status  
DELETE /api/machines/:id

Reservations:

GET /api/reservations  
GET /api/reservations/:email  
POST /api/reservations  
DELETE /api/reservations/:id

## Database Tables

The system uses three main PostgreSQL tables:

- users
- machines
- reservations

## Main System Rules

- Users can register and log in.
- Admin and student users are redirected to different panels.
- Students can reserve washing and drying machines.
- Reservations are created using 10-minute time slots.
- Reservation conflicts are prevented by checking time intervals.
- Reservations cannot exceed the laundry closing time.
- Users cannot create duplicate daily reservations of the same type.
- Admin users can add, delete, and update machine status.
- Admin users can view and cancel reservations.
- Broken machines are marked and cannot be reserved.

## Docker Services

The Docker setup includes:

- PostgreSQL database container
- Node.js / Express backend container

## Future Improvements

- Live deployment with Render or Railway
- Password reset via email
- JWT-based authentication
- Push notifications
- Admin analytics dashboard
- App Store / Play Store testing release

## Author

Developed by Demet Deniz.
