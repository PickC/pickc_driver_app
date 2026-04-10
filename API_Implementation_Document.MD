# PickC Driver App — API Implementation Document

> **Base URL:** `https://<your-api-host>/api`
> **Auth:** All endpoints except Login and OTP require `Authorization: Bearer <access_token>` header.
> **Content-Type:** `application/json`

---

## Table of Contents

1. [Authentication](#1-authentication)
2. [Driver Profile](#2-driver-profile)
3. [Lookup / Reference Data](#3-lookup--reference-data)
4. [Nearby Bookings & Booking Actions](#4-nearby-bookings--booking-actions)
5. [Trip Management](#5-trip-management)
6. [GPS Location Reporting](#6-gps-location-reporting)
7. [Billing & Payments](#7-billing--payments)
8. [Booking Status Reference](#8-booking-status-reference)
9. [Implementation Flow](#9-implementation-flow)

---

## 1. Authentication

### 1.1 Driver Login

**POST** `/auth/driver/login`
Auth: **Not required**

> Driver logs in using their assigned `DriverId` and password. Optionally send GPS coordinates on login to mark availability.

**Request:**
```json
{
  "driverId": "DRV001",
  "password": "DriverPass@123",
  "latitude": 12.9716,
  "longitude": 77.5946
}
```

**Response 200:**
```json
{
  "accessToken": "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...",
  "refreshToken": "dGhpcyBpcyBhIHJlZnJlc2ggdG9rZW4...",
  "expiresIn": 3600,
  "userType": "DRIVER",
  "userId": "DRV001"
}
```

**Response 401:**
```json
{
  "message": "Invalid credentials"
}
```

> Store `accessToken`, `refreshToken`, and `userId` (DriverId) securely in local storage.

---

### 1.2 Refresh Token

**POST** `/auth/refresh`
Auth: **Not required**

**Request:**
```json
{
  "accessToken": "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...",
  "refreshToken": "dGhpcyBpcyBhIHJlZnJlc2ggdG9rZW4..."
}
```

**Response 200:**
```json
{
  "accessToken": "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...(new)",
  "refreshToken": "dGhpcyBpcyBhIHJlZnJlc2ggdG9rZW4...(new)",
  "expiresIn": 3600,
  "userType": "DRIVER",
  "userId": "DRV001"
}
```

**Response 401:**
```json
{
  "message": "Invalid or expired refresh token"
}
```

---

### 1.3 Logout

**POST** `/auth/logout`
Auth: **Required**

**Request body:** _(empty)_

**Response 200:**
```json
{
  "message": "Logged out successfully"
}
```

---

## 2. Driver Profile

### 2.1 Get Driver Profile

**GET** `/master/drivers/{driverId}`
Auth: **Required**

**Example:** `GET /master/drivers/DRV001`

**Response 200:**
```json
{
  "driverID": "DRV001",
  "driverName": "Suresh Patel",
  "vehicleNo": "KA01AB1234",
  "mobileNo": "9988776655",
  "phoneNo": null,
  "licenseNo": "KA0120180012345",
  "status": true,
  "operatorID": "OPR001",
  "isVerified": true,
  "fatherName": "Ramesh Patel",
  "dateOfBirth": "1990-05-20T00:00:00Z",
  "placeOfBirth": "Mysore",
  "gender": 1,
  "maritialStatus": 1,
  "panNo": "ABCDE1234F",
  "aadharCardNo": "1234 5678 9012",
  "nationality": "Indian",
  "vehicleRCNo": "KA012026001234",
  "addresses": [
    {
      "addressId": 5,
      "addressLinkID": "DRV001",
      "seqNo": 1,
      "addressType": "PERMANENT",
      "address1": "56, Gandhi Nagar",
      "address2": "Mysore Road",
      "cityName": "Bangalore",
      "stateName": "Karnataka",
      "zipCode": "560026",
      "mobileNo": "9988776655",
      "contact": "Suresh Patel",
      "email": "suresh@example.com",
      "fullAddress": "56, Gandhi Nagar, Mysore Road, Bangalore - 560026"
    }
  ],
  "attachments": [],
  "bankDetails": {
    "driverID": "DRV001",
    "bankName": "State Bank of India",
    "branch": "Rajajinagar",
    "accountNumber": "31234567890",
    "accountType": "SAVINGS",
    "ifsc": "SBIN0001234",
    "accountName": "Suresh Patel"
  }
}
```

---

## 3. Lookup / Reference Data

> Fetch these once on app startup and cache locally.

### 3.1 Get Vehicle Types

**GET** `/master/lookups/vehicle-types`
Auth: **Required**

**Response 200:**
```json
[
  {
    "lookupID": 1,
    "lookupCode": "MINI_TRUCK",
    "lookupDescription": "Mini Truck (< 1 Ton)",
    "lookupCategory": "VehicleType",
    "image": "vehicle_mini_truck.png"
  },
  {
    "lookupID": 2,
    "lookupCode": "TRUCK_1_TON",
    "lookupDescription": "1 Ton Truck",
    "lookupCategory": "VehicleType",
    "image": "vehicle_1ton.png"
  }
]
```

---

### 3.2 Get Vehicle Groups

**GET** `/master/lookups/vehicle-groups`
Auth: **Required**

**Response 200:**
```json
[
  {
    "lookupID": 10,
    "lookupCode": "OPEN",
    "lookupDescription": "Open Body",
    "lookupCategory": "VehicleGroup",
    "image": null
  },
  {
    "lookupID": 11,
    "lookupCode": "CLOSED",
    "lookupDescription": "Closed Body",
    "lookupCategory": "VehicleGroup",
    "image": null
  }
]
```

---

### 3.3 Get Cargo Types

**GET** `/master/lookups/cargo-types`
Auth: **Required**

**Response 200:**
```json
[
  {
    "lookupID": 20,
    "lookupCode": "HOUSEHOLD",
    "lookupDescription": "Household Goods",
    "lookupCategory": "CargoType",
    "image": null
  },
  {
    "lookupID": 21,
    "lookupCode": "COMMERCIAL",
    "lookupDescription": "Commercial Goods",
    "lookupCategory": "CargoType",
    "image": null
  }
]
```

---

## 4. Nearby Bookings & Booking Actions

### 4.1 Get Nearby Available Bookings

**GET** `/booking/bookings/nearby?lat={lat}&lng={lng}&range={km}`
Auth: **Required**

> Call this when the driver is online and looking for jobs. Default range = 10 km.

**Query Parameters:**

| Parameter | Type    | Required | Description                    |
|-----------|---------|----------|--------------------------------|
| lat       | decimal | Yes      | Driver's current latitude      |
| lng       | decimal | Yes      | Driver's current longitude     |
| range     | double  | No       | Search radius in km (default 10)|

**Example:** `GET /booking/bookings/nearby?lat=12.9716&lng=77.5946&range=15`

**Response 200:**
```json
[
  {
    "bookingNo": "BK20260407001",
    "customerID": "9876543210",
    "locationFrom": "12, MG Road, Bangalore",
    "locationTo": "45, Church Street, Bangalore",
    "cargoDescription": "2-seater sofa and 4 boxes",
    "vehicleType": 1,
    "vehicleGroup": 10,
    "cargoType": "HOUSEHOLD",
    "loadingUnLoading": 31,
    "latitude": 12.9716,
    "longitude": 77.5946,
    "toLatitude": 12.9352,
    "toLongitude": 77.6245,
    "requiredDate": "2026-04-10T09:00:00Z",
    "distanceKm": 3.2
  }
]
```

---

### 4.2 Accept Booking (Confirm)

**PUT** `/booking/bookings/confirm`
Auth: **Required**

> Driver accepts a booking. This assigns the driver and vehicle to the booking.

**Request:**
```json
{
  "bookingNo": "BK20260407001",
  "driverID": "DRV001",
  "vehicleNo": "KA01AB1234"
}
```

**Response 200:**
```json
{
  "message": "Booking confirmed"
}
```

**Response 400:**
```json
{
  "message": "Booking cannot be confirmed"
}
```

---

### 4.3 Cancel Booking (by Driver)

**PUT** `/booking/bookings/cancel-by-driver`
Auth: **Required**

**Request:**
```json
{
  "bookingNo": "BK20260407001",
  "driverID": "DRV001",
  "cancelRemarks": "Vehicle breakdown"
}
```

**Response 200:**
```json
{
  "message": "Booking cancelled by driver"
}
```

**Response 400:**
```json
{
  "message": "Booking cannot be cancelled"
}
```

---

### 4.4 Mark Reached Pickup Location

**PUT** `/booking/bookings/{bookingNo}/reach-pickup`
Auth: **Required**

**Example:** `PUT /booking/bookings/BK20260407001/reach-pickup`

**Request body:** _(empty)_

**Response 200:**
```json
{
  "message": "Reached pickup location"
}
```

---

### 4.5 Mark Reached Destination

**PUT** `/booking/bookings/{bookingNo}/reach-destination`
Auth: **Required**

**Example:** `PUT /booking/bookings/BK20260407001/reach-destination`

**Request body:** _(empty)_

**Response 200:**
```json
{
  "message": "Reached destination"
}
```

---

### 4.6 Complete Booking

**PUT** `/booking/bookings/{bookingNo}/complete`
Auth: **Required**

**Example:** `PUT /booking/bookings/BK20260407001/complete`

**Request body:** _(empty)_

**Response 200:**
```json
{
  "message": "Booking completed"
}
```

**Response 400:**
```json
{
  "message": "Booking cannot be completed"
}
```

---

### 4.7 Get My Bookings (Assigned to Driver)

**GET** `/booking/bookings/driver/{driverId}`
Auth: **Required**

**Example:** `GET /booking/bookings/driver/DRV001`

**Response 200:** _(array of BookingDto)_
```json
[
  {
    "bookingNo": "BK20260407001",
    "bookingDate": "2026-04-07T08:15:00Z",
    "customerID": "9876543210",
    "locationFrom": "12, MG Road, Bangalore",
    "locationTo": "45, Church Street, Bangalore",
    "driverID": "DRV001",
    "vehicleNo": "KA01AB1234",
    "isConfirm": true,
    "isComplete": false,
    "isCancel": false,
    "isReachPickUp": false,
    "isReachDestination": false,
    "status": 1
  }
]
```

---

### 4.8 Get Booking Details

**GET** `/booking/bookings/{bookingNo}`
Auth: **Required**

**Example:** `GET /booking/bookings/BK20260407001`

**Response 200:**
```json
{
  "bookingNo": "BK20260407001",
  "bookingDate": "2026-04-07T08:15:00Z",
  "customerID": "9876543210",
  "requiredDate": "2026-04-10T09:00:00Z",
  "locationFrom": "12, MG Road, Bangalore",
  "locationTo": "45, Church Street, Bangalore",
  "cargoDescription": "2-seater sofa and 4 boxes",
  "vehicleType": 1,
  "vehicleGroup": 10,
  "cargoType": "HOUSEHOLD",
  "payLoad": "500 KG",
  "loadingUnLoading": 31,
  "remarks": "Handle with care",
  "latitude": 12.9716,
  "longitude": 77.5946,
  "toLatitude": 12.9352,
  "toLongitude": 77.6245,
  "receiverMobileNo": "9123456780",
  "isConfirm": true,
  "confirmDate": "2026-04-07T08:45:00Z",
  "driverID": "DRV001",
  "vehicleNo": "KA01AB1234",
  "isCancel": false,
  "isComplete": false,
  "isReachPickUp": false,
  "isReachDestination": false,
  "status": 1
}
```

---

## 5. Trip Management

### 5.1 Start Trip

**POST** `/trip/trips`
Auth: **Required**

> Call this when the driver physically starts the trip (leaves pickup location with cargo).

**Request:**
```json
{
  "tripID": "",
  "customerMobile": "9876543210",
  "driverID": "DRV001",
  "vehicleNo": "KA01AB1234",
  "vehicleType": 1,
  "vehicleGroup": 10,
  "locationFrom": "12, MG Road, Bangalore",
  "locationTo": "45, Church Street, Bangalore",
  "distance": 8.5,
  "waitingMinutes": 5,
  "totalWeight": "500 KG",
  "cargoDescription": "2-seater sofa and 4 boxes",
  "remarks": "Handle with care",
  "latitude": 12.9716,
  "longitude": 77.5946,
  "bookingNo": "BK20260407001"
}
```

> Leave `tripID` as empty string — the server generates it.

**Response 200:**
```json
{
  "message": "Trip saved successfully"
}
```

**Response 400:**
```json
{}
```

---

### 5.2 Get My Current Active Trip

**GET** `/trip/trips/driver/{driverId}/current`
Auth: **Required**

**Example:** `GET /trip/trips/driver/DRV001/current`

**Response 200:**
```json
{
  "tripID": "TRP20260407001",
  "tripDate": "2026-04-07T10:00:00Z",
  "customerMobile": "9876543210",
  "driverID": "DRV001",
  "vehicleNo": "KA01AB1234",
  "vehicleType": 1,
  "vehicleGroup": 10,
  "locationFrom": "12, MG Road, Bangalore",
  "locationTo": "45, Church Street, Bangalore",
  "distance": 8.5,
  "startTime": "2026-04-07T10:00:00Z",
  "endTime": null,
  "tripMinutes": 0,
  "waitingMinutes": 5,
  "totalWeight": "500 KG",
  "cargoDescription": "2-seater sofa and 4 boxes",
  "remarks": "Handle with care",
  "latitude": 12.9716,
  "longitude": 77.5946,
  "tripEndLat": null,
  "tripEndLong": null,
  "distanceTravelled": 0,
  "bookingNo": "BK20260407001"
}
```

**Response 404:**
```json
{
  "message": "No active trip found"
}
```

---

### 5.3 Get All My Trips

**GET** `/trip/trips/driver/{driverId}`
Auth: **Required**

**Example:** `GET /trip/trips/driver/DRV001`

**Response 200:** _(array of TripDto — same structure as 5.2)_

---

### 5.4 End Trip

**PUT** `/trip/trips/end`
Auth: **Required**

> Call this when the driver completes delivery and is ready to generate an invoice.

**Request:**
```json
{
  "tripID": "TRP20260407001",
  "tripEndLat": 12.9352,
  "tripEndLong": 77.6245,
  "distanceTravelled": 9.1,
  "tripMinutes": 42
}
```

**Response 200:**
```json
{
  "message": "Trip ended successfully"
}
```

**Response 400:**
```json
{
  "message": "Trip cannot be ended"
}
```

---

### 5.5 Update Distance Travelled (During Trip)

**PATCH** `/trip/trips/distance`
Auth: **Required**

> Call periodically (every 1–2 minutes) while trip is active to update distance.

**Request:**
```json
{
  "tripID": "TRP20260407001",
  "distanceTravelled": 4.7
}
```

**Response 200:**
```json
{
  "message": "Distance updated"
}
```

---

## 6. GPS Location Reporting

### 6.1 Report Driver Location (Trip Monitor)

**POST** `/trip/monitors`
Auth: **Required**

> Call this every 10–15 seconds while on an active trip. This enables customers to track the driver in real time.

**Request:**
```json
{
  "driverID": "DRV001",
  "tripID": "TRP20260407001",
  "vehicleNo": "KA01AB1234",
  "latitude": 12.9620,
  "longitude": 77.5980,
  "tripType": 1
}
```

> **tripType values:**
> - `0` = Idle / Going to pickup
> - `1` = In transit (loaded)
> - `2` = Returning

**Response 200:**
```json
{
  "message": "Trip monitor saved"
}
```

---

### 6.2 Get My Location History for a Trip

**GET** `/trip/monitors/driver/{driverId}`
Auth: **Required**

**Example:** `GET /trip/monitors/driver/DRV001`

**Response 200:**
```json
[
  {
    "driverID": "DRV001",
    "tripID": "TRP20260407001",
    "vehicleNo": "KA01AB1234",
    "refreshDate": "2026-04-07T10:12:35Z",
    "latitude": 12.9620,
    "longitude": 77.5980,
    "tripType": 1
  }
]
```

---

## 7. Billing & Payments

### 7.1 Create Invoice (after Trip End)

**POST** `/billing/invoices`
Auth: **Required**

> Call this immediately after a successful Trip End to generate the invoice.

**Request:**
```json
{
  "invoiceNo": "",
  "tripID": "TRP20260407001",
  "tripAmount": 450.00,
  "taxAmount": 45.00,
  "tipAmount": 20.00,
  "totalAmount": 515.00,
  "paymentType": 1,
  "bookingNo": "BK20260407001"
}
```

> Leave `invoiceNo` as empty string — the server generates it.
> **paymentType values:** `1` = Cash, `2` = Online / UPI, `3` = Wallet

**Response 200:**
```json
{
  "message": "Invoice saved successfully"
}
```

---

### 7.2 Mark Invoice as Paid

**PUT** `/billing/invoices/pay`
Auth: **Required**

> Call when customer makes payment (cash collection or online payment confirmation).

**Request:**
```json
{
  "invoiceNo": "INV20260407001",
  "tripID": "TRP20260407001",
  "paidAmount": 515.00
}
```

**Response 200:**
```json
{
  "message": "Invoice marked as paid"
}
```

**Response 400:**
```json
{
  "message": "Invoice cannot be marked as paid"
}
```

---

### 7.3 Get My Payment History

**GET** `/billing/drivers/{driverId}/payments`
Auth: **Required**

**Example:** `GET /billing/drivers/DRV001/payments`

**Response 200:**
```json
[
  {
    "createdOn": "2026-04-07",
    "paidAmount": 515.00
  },
  {
    "createdOn": "2026-04-06",
    "paidAmount": 380.00
  }
]
```

---

### 7.4 Get Earnings Summary (Dashboard)

**GET** `/billing/drivers/{driverId}/summary`
Auth: **Required**

**Example:** `GET /billing/drivers/DRV001/summary`

**Response 200:**
```json
{
  "currentBalance": 4250.00,
  "todaySummary": 895.00,
  "todayBookings": 3,
  "todayPayment": 515.00,
  "lastPayment": 380.00
}
```

---

### 7.5 Get Invoice by Trip ID

**GET** `/billing/invoices/trip/{tripId}`
Auth: **Required**

**Example:** `GET /billing/invoices/trip/TRP20260407001`

**Response 200:**
```json
[
  {
    "invoiceNo": "INV20260407001",
    "tripID": "TRP20260407001",
    "invoiceDate": "2026-04-07T13:00:00Z",
    "tripAmount": 450.00,
    "taxAmount": 45.00,
    "tipAmount": 20.00,
    "totalAmount": 515.00,
    "paymentType": 1,
    "paidAmount": 515.00,
    "createdOn": "2026-04-07T13:00:00Z",
    "isMailSent": false,
    "bookingNo": "BK20260407001",
    "isPaid": true,
    "paidDate": "2026-04-07T13:15:00Z"
  }
]
```

---

## 8. Booking Status Reference

| Status | Meaning                    |
|--------|----------------------------|
| 0      | New / Pending              |
| 1      | Confirmed (Driver assigned)|
| 2      | Driver at Pickup           |
| 3      | In Transit                 |
| 4      | Delivered                  |
| 5      | Completed                  |
| 6      | Cancelled by Customer      |
| 7      | Cancelled by Driver        |

---

## 9. Implementation Flow

### Driver Login Flow
```
1. POST /auth/driver/login          → Login with driverId + password + GPS
2. Store accessToken, refreshToken, userId (driverId)
3. GET  /master/drivers/{driverId}  → Load profile
4. GET  /master/lookups/vehicle-types, /vehicle-groups, /cargo-types → Cache lookups
```

### Accept & Execute a Job Flow
```
1. GET  /booking/bookings/nearby?lat=&lng=     → Browse nearby bookings
2. PUT  /booking/bookings/confirm              → Accept booking
3. [Driver travels to pickup location]
4. PUT  /booking/bookings/{bookingNo}/reach-pickup    → Mark arrived at pickup
5. POST /trip/trips                            → Start trip
6. [Periodically while driving]
   - POST /trip/monitors                       → Report GPS location (every 10-15s)
   - PATCH /trip/trips/distance                → Update distance (every 1-2 min)
7. PUT  /booking/bookings/{bookingNo}/reach-destination → Mark arrived at destination
8. PUT  /trip/trips/end                        → End trip with final coordinates
9. POST /billing/invoices                      → Generate invoice
10. PUT /booking/bookings/{bookingNo}/complete → Complete the booking
11. PUT /billing/invoices/pay                  → Mark payment received
```

### Earnings Check Flow
```
1. GET /billing/drivers/{driverId}/summary   → Dashboard totals
2. GET /billing/drivers/{driverId}/payments  → Payment history
```

### Token Refresh Flow
```
1. On 401 Unauthorized response:
2. POST /auth/refresh  → Get new tokens
3. Retry original request with new accessToken
4. If refresh also fails → redirect to Login screen
```

---

*Last Updated: 2026-04-07*
*Generated from PickC Core API — src/Modules/*
