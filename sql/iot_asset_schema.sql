-- ============================================================
-- ENUM TYPE DEFINITIONS
-- ============================================================
CREATE TYPE unit_status_enum AS ENUM (
    'Active',
    'Inactive',
    'Under_Maintenance',
    'Decommissioned'
);

CREATE TYPE sensor_status_enum AS ENUM (
    'Active',
    'Inactive',
    'Faulty',
    'Replaced'
);

-- ============================================================
-- 1. LOCATIONS TABLE
-- ============================================================
CREATE TABLE locations (
    location_id     SERIAL PRIMARY KEY,
    location_code   VARCHAR(10) UNIQUE NOT NULL,   -- e.g., LOC01
    location_name   VARCHAR(100) NOT NULL,
    address         VARCHAR(255),
    city            VARCHAR(100),
    country         VARCHAR(50)
);

-- ============================================================
-- 2. UNITS TABLE
-- ============================================================
CREATE TABLE units (
    unit_id         SERIAL PRIMARY KEY,
    unit_code       VARCHAR(10) UNIQUE NOT NULL,   -- e.g., U001
    location_id     INT NOT NULL,
    unit_name       VARCHAR(100) NOT NULL,
    floor_number    INT,
    room_number     VARCHAR(20),
    status          unit_status_enum DEFAULT 'Active',
    FOREIGN KEY (location_id)
        REFERENCES locations(location_id)
        ON UPDATE CASCADE
        ON DELETE RESTRICT
);

-- ============================================================
-- 3. SENSORS TABLE
-- ============================================================
CREATE TABLE sensors (
    sensor_id       SERIAL PRIMARY KEY,
    sensor_code     VARCHAR(20) UNIQUE NOT NULL,   -- e.g., S001
    sensor_type     VARCHAR(50) NOT NULL,          -- e.g., 'Temperature', 'Humidity', 'Occupancy'
    manufacturer    VARCHAR(100),
    model_number    VARCHAR(50),
    calibration_date DATE,
    status          sensor_status_enum DEFAULT 'Active',
    purchase_date   DATE,
    warranty_expiry DATE,
    remarks         TEXT
);

-- ============================================================
-- 4. SENSOR_PLACEMENTS TABLE
-- ============================================================
CREATE TABLE sensor_placements (
    placement_id    SERIAL PRIMARY KEY,
    sensor_id       INT NOT NULL,
    unit_id         INT NOT NULL,
    placed_at       TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    removed_at      TIMESTAMP,
    notes           TEXT,
    FOREIGN KEY (sensor_id)
        REFERENCES sensors(sensor_id)
        ON UPDATE CASCADE
        ON DELETE CASCADE,
    FOREIGN KEY (unit_id)
        REFERENCES units(unit_id)
        ON UPDATE CASCADE
        ON DELETE CASCADE
);

-- ============================================================
-- 5. TECHNICIANS TABLE
-- ============================================================
CREATE TABLE technicians (
    technician_id   SERIAL PRIMARY KEY,
    technician_code VARCHAR(10) UNIQUE NOT NULL,   -- e.g., TECH01
    technician_name VARCHAR(100) NOT NULL,
    contact_number  VARCHAR(30),
    email           VARCHAR(100) UNIQUE,
    specialization  VARCHAR(100)
);

-- ============================================================
-- 6. MAINTENANCE_HISTORY TABLE
-- ============================================================
CREATE TABLE maintenance_history (
    maintenance_id  SERIAL PRIMARY KEY,
    maintenance_code VARCHAR(15) UNIQUE NOT NULL,  -- e.g., MNT001
    sensor_id       INT NOT NULL,
    technician_id   INT,
    maintenance_date TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    maintenance_type VARCHAR(50),                  -- e.g., 'Repair', 'Calibration', 'Replacement'
    description     TEXT,
    next_due_date   DATE,
    FOREIGN KEY (sensor_id)
        REFERENCES sensors(sensor_id)
        ON UPDATE CASCADE
        ON DELETE CASCADE,
    FOREIGN KEY (technician_id)
        REFERENCES technicians(technician_id)
        ON UPDATE CASCADE
        ON DELETE SET NULL
);
