# NeoHouse

## Home Automation with Smart Parking and Energy Consumption Prediction System

NeoHouse is a final-year IoT project designed to provide a smart, secure, and energy-aware home automation solution. The system combines IoT-based appliance control, environmental monitoring, smart parking, security alerts, and machine-learning-based energy consumption prediction in a single platform.

## Project Overview

The project uses an ESP32-based IoT system together with a Flutter mobile application, backend APIs, a database, and machine learning. Users can monitor their home environment, control connected appliances remotely, receive safety/security information, manage smart parking, and estimate energy consumption.

## Main Features

- Remote control of home appliances
- Temperature and humidity monitoring
- Smoke/gas monitoring and alerts
- Motion/intrusion detection
- Smart parking entry and exit system
- RFID-based vehicle identification
- IR sensor-based vehicle detection
- Servo-controlled parking gate
- Energy consumption prediction using machine learning
- Mobile application for monitoring and control
- User authentication and OTP functionality

## Repository Structure

```text
Final-year-project/
├── iot_control_app/     # Flutter mobile application
├── neohouse_backend/    # Backend/API services
├── neohouse_ml/         # Machine-learning components
├── .gitignore
└── README.md
```

## Technologies Used

### Mobile Application
- Flutter
- Dart

### IoT / Hardware
- ESP32
- DHT11 temperature and humidity sensor
- MQ-2 smoke/gas sensor
- PIR motion sensor
- IR sensors
- RC522 RFID module
- Servo motor
- Relay module
- OLED display
- Buzzer and LEDs

### Backend
- Node.js
- Express.js
- MongoDB
- JWT authentication
- Email/OTP services
- FastAPI integration for ML services

### Machine Learning
- Python
- Regression-based energy consumption prediction
- FastAPI for serving prediction functionality

## System Modules

### 1. Home Automation
Users can control connected electrical appliances through the mobile application. Commands from the application are communicated to the IoT system to operate appliances through relays.

### 2. Environmental Monitoring
The system monitors important environmental conditions such as temperature, humidity, and smoke/gas levels using connected sensors.

### 3. Home Security
A PIR sensor is used for motion/intrusion detection. The system can notify the user when suspicious activity or unsafe sensor readings are detected.

### 4. Smart Parking
The parking module combines RFID, IR sensors, and a servo motor to automate vehicle entry and exit. RFID is used for identification while IR sensors detect vehicles at the entry and exit points.

### 5. Energy Consumption Prediction
The machine-learning module predicts energy consumption using relevant household and environmental input parameters. The prediction service is integrated with the application through an API.

## Mobile Application

The Flutter application provides the main interface for users. Major sections include:

- Dashboard
- Appliance controls
- Sensor monitoring
- Alerts
- Energy prediction
- Authentication/OTP

## Basic Setup

### Flutter Application

```bash
cd iot_control_app
flutter pub get
flutter run
```

### Backend

```bash
cd neohouse_backend
npm install
npm start
```

Configure the required environment variables such as database connection information, authentication secrets, and email credentials before starting the backend.

### Machine Learning Service

```bash
cd neohouse_ml
pip install -r requirements.txt
```

Start the FastAPI/ML service using the entry point provided inside the `neohouse_ml` directory.

> Configuration details such as API URLs, database credentials, email credentials, and IoT platform credentials should be stored securely and should not be committed to the repository.

## Project Objectives

- Develop a convenient IoT-based home automation system.
- Enable remote monitoring and control of household appliances.
- Improve home safety through smoke and intrusion monitoring.
- Automate parking access using RFID and sensors.
- Apply machine learning to predict household energy consumption.
- Integrate IoT, mobile, backend, database, and ML technologies into one practical system.

## Future Improvements

- Real-time push notifications
- Improved energy prediction using larger datasets
- Multiple-home and multiple-user support
- Advanced energy analytics and visualization
- Camera-based security integration
- Cloud deployment
- Voice assistant integration

## Academic Project

**Project:** NeoHouse: Home Automation with Smart Parking and Energy Consumption Prediction System  
**Department:** Information Technology  
**Institution:** Nepal College of Information Technology (NCIT)

### Team Members

- Ram Kumar Isar
- Krishna Bishwakarma
- Gajendra Thakur
- Aavash Joshi
- Prabin Kumar Sah

**Supervisor:** Er. Roshan Kumar Sah

## Disclaimer

This repository was developed as an academic final-year project. Configuration values, credentials, API keys, and other sensitive information should be kept private when deploying or extending the system.

## License

This project is intended primarily for educational and academic purposes.
