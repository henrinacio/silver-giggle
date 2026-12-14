CREATE TABLE IF NOT EXISTS brand (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    name TEXT NOT NULL,
    CONSTRAINT ck_brand_name_not_blank CHECK (trim(name) <> ''),
    CONSTRAINT ck_brand_name_length CHECK (length(name) <= 100)
);

-- statement-separator

CREATE UNIQUE INDEX IF NOT EXISTS uq_brand_name ON brand (lower(trim(name)));

-- statement-separator

CREATE TABLE IF NOT EXISTS vehicle (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    brand_id INTEGER NOT NULL,
    model TEXT NOT NULL,
    year INTEGER NOT NULL,
    license_plate TEXT NOT NULL,
    type TEXT NOT NULL,
    doors INTEGER,
    engine_capacity INTEGER,
    load_capacity REAL,
    CONSTRAINT fk_vehicle_brand FOREIGN KEY (brand_id)
        REFERENCES brand (id) ON DELETE RESTRICT,
    CONSTRAINT uq_vehicle_license_plate UNIQUE (license_plate),
    CONSTRAINT ck_vehicle_model_not_blank CHECK (trim(model) <> ''),
    CONSTRAINT ck_vehicle_model_length CHECK (length(model) <= 100),
    CONSTRAINT ck_vehicle_year_integer CHECK (typeof(year) = 'integer'),
    CONSTRAINT ck_vehicle_license_plate_format CHECK (
        length(license_plate) = 7
        AND license_plate GLOB '[A-Z][A-Z][A-Z][0-9][A-Z0-9][0-9][0-9]'
    ),
    CONSTRAINT ck_vehicle_type CHECK (type IN ('car', 'motorcycle', 'truck')),
    CONSTRAINT ck_vehicle_doors CHECK (
        (type = 'car' AND doors IS NOT NULL AND doors > 0)
        OR (type <> 'car' AND doors IS NULL)
    ),
    CONSTRAINT ck_vehicle_engine_capacity CHECK (
        (type = 'motorcycle' AND engine_capacity IS NOT NULL AND engine_capacity > 0)
        OR (type <> 'motorcycle' AND engine_capacity IS NULL)
    ),
    CONSTRAINT ck_vehicle_load_capacity CHECK (
        (type = 'truck' AND load_capacity IS NOT NULL AND load_capacity > 0)
        OR (type <> 'truck' AND load_capacity IS NULL)
    )
);

-- statement-separator

CREATE TABLE IF NOT EXISTS transaction_log (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    operation_type TEXT NOT NULL,
    operation_date TEXT NOT NULL DEFAULT (datetime('now')),
    vehicle_id INTEGER,
    CONSTRAINT ck_transaction_log_operation CHECK (operation_type IN ('INSERT', 'UPDATE', 'DELETE'))
);

-- statement-separator

CREATE TRIGGER IF NOT EXISTS trg_vehicle_validate_year_insert
BEFORE INSERT ON vehicle
WHEN NEW.year < 1950 OR NEW.year > CAST(strftime('%Y', 'now') AS INTEGER)
BEGIN
    SELECT RAISE(ABORT, 'year_out_of_range');
END;

-- statement-separator

CREATE TRIGGER IF NOT EXISTS trg_vehicle_validate_year_update
BEFORE UPDATE ON vehicle
WHEN NEW.year < 1950 OR NEW.year > CAST(strftime('%Y', 'now') AS INTEGER)
BEGIN
    SELECT RAISE(ABORT, 'year_out_of_range');
END;

-- statement-separator

CREATE TRIGGER IF NOT EXISTS trg_vehicle_log_insert
AFTER INSERT ON vehicle
BEGIN
    INSERT INTO transaction_log (operation_type, vehicle_id)
    VALUES ('INSERT', NEW.id);
END;

-- statement-separator

CREATE TRIGGER IF NOT EXISTS trg_vehicle_log_update
AFTER UPDATE ON vehicle
BEGIN
    INSERT INTO transaction_log (operation_type, vehicle_id)
    VALUES ('UPDATE', NEW.id);
END;

-- statement-separator

CREATE TRIGGER IF NOT EXISTS trg_vehicle_log_delete
AFTER DELETE ON vehicle
BEGIN
    INSERT INTO transaction_log (operation_type, vehicle_id)
    VALUES ('DELETE', OLD.id);
END;