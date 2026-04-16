# Hospital Management System

A simple web app to manage hospital data like patients, doctors, appointments and treatments. It also shows analytics like top doctors, revenue trends, common diseases etc.

## Files

```
schema.sql        - database tables, procedures and sample data
app.py            - backend server
static/index.html - frontend page
static/style.css  - styles
static/script.js  - frontend logic
```

## How to Run

### 1. Setup Database

Open MySQL and run the schema file:

```
mysql -u root -p < schema.sql
```

### 2. Set Your MySQL Password

Open `app.py` and change the password on line 10:

```python
'password':'YOUR_PASSWORD'
```

### 3. Install Dependencies

```
pip install -r requirements.txt
```

### 4. Start the Server

```
python app.py
```

Then open http://localhost:5000 in your browser.

## Features

- Add and view patients, doctors, appointments, treatments
- Dashboard with summary cards and bar charts
- Analytics section with tables for doctor performance, revenue, disease trends, visit frequency
