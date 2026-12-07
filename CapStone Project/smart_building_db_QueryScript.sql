
CREATE SCHEMA IF NOT EXISTS `smart_building_db` DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci ;
USE `smart_building_db` ;

-- -----------------------------------------------------
-- Table `smart_building_db`.`buildings`
-- -----------------------------------------------------
CREATE TABLE IF NOT EXISTS `smart_building_db`.`buildings` (
  `building_id` INT NOT NULL AUTO_INCREMENT,
  `name` VARCHAR(255) NOT NULL,
  `location` VARCHAR(255) NOT NULL,
  PRIMARY KEY (`building_id`))
ENGINE = InnoDB
DEFAULT CHARACTER SET = utf8mb4
COLLATE = utf8mb4_0900_ai_ci;
-- -----------------------------------------------------
-- Table `smart_building_db`.`zones`
-- -----------------------------------------------------
CREATE TABLE IF NOT EXISTS `smart_building_db`.`zones` (
  `zone_id` INT NOT NULL AUTO_INCREMENT,
  `building_id` INT NOT NULL,
  `name` VARCHAR(255) NOT NULL,
  `tariff_per_kwh` DECIMAL(10,4) NOT NULL,
  PRIMARY KEY (`zone_id`),
  INDEX `fk_zones_buildings` (`building_id` ASC)  ,
  CONSTRAINT `fk_zones_buildings`
    FOREIGN KEY (`building_id`)
    REFERENCES `smart_building_db`.`buildings` (`building_id`)
    ON DELETE CASCADE
    ON UPDATE CASCADE)
ENGINE = InnoDB
DEFAULT CHARACTER SET = utf8mb4
COLLATE = utf8mb4_0900_ai_ci;
-- -----------------------------------------------------
-- Table `smart_building_db`.`devices`
-- -----------------------------------------------------
CREATE TABLE IF NOT EXISTS `smart_building_db`.`devices` (
  `device_id` INT NOT NULL AUTO_INCREMENT,
  `zone_id` INT NOT NULL,
  `name` VARCHAR(255) NOT NULL,
  `device_type` VARCHAR(255) NOT NULL,
  `status` ENUM('ACTIVE', 'FAULTY') NOT NULL,
  PRIMARY KEY (`device_id`),
  INDEX `fk_devices_zones` (`zone_id` ASC)  ,
  CONSTRAINT `fk_devices_zones`
    FOREIGN KEY (`zone_id`)
    REFERENCES `smart_building_db`.`zones` (`zone_id`)
    ON DELETE CASCADE
    ON UPDATE CASCADE)
ENGINE = InnoDB
DEFAULT CHARACTER SET = utf8mb4
COLLATE = utf8mb4_0900_ai_ci;
-- -----------------------------------------------------
-- Table `smart_building_db`.`threshold_rules`
-- -----------------------------------------------------
CREATE TABLE IF NOT EXISTS `smart_building_db`.`threshold_rules` (
  `rule_id` INT NOT NULL AUTO_INCREMENT,
  `device_id` INT NOT NULL,
  `metric_type` VARCHAR(255) NOT NULL,
  `min_value` DECIMAL(10,4) NOT NULL,
  `max_value` DECIMAL(10,4) NOT NULL,
  PRIMARY KEY (`rule_id`),
  INDEX `fk_threshold_rules_devices` (`device_id` ASC)  ,
  CONSTRAINT `fk_threshold_rules_devices`
    FOREIGN KEY (`device_id`)
    REFERENCES `smart_building_db`.`devices` (`device_id`)
    ON DELETE CASCADE
    ON UPDATE CASCADE)
ENGINE = InnoDB
DEFAULT CHARACTER SET = utf8mb4
COLLATE = utf8mb4_0900_ai_ci;


-- -----------------------------------------------------
-- Table `smart_building_db`.`alerts`
-- -----------------------------------------------------
CREATE TABLE IF NOT EXISTS `smart_building_db`.`alerts` (
  `alert_id` INT NOT NULL AUTO_INCREMENT,
  `device_id` INT NOT NULL,
  `threshold_rules_rule_id` INT NOT NULL,
  `reading_id` INT NOT NULL,
  `message` VARCHAR(255) NOT NULL,
  `resolved` TINYINT(1) NOT NULL,
  `created_at` TIMESTAMP NOT NULL,
  PRIMARY KEY (`alert_id`),
  INDEX `fk_alerts_devices` (`device_id` ASC)  ,
  INDEX `fk_alerts_threshold_rules` (`threshold_rules_rule_id` ASC)  ,
  INDEX `fk_alerts_sensor_readings` (`reading_id` ASC)  ,
  CONSTRAINT `fk_alerts_devices`
    FOREIGN KEY (`device_id`)
    REFERENCES `smart_building_db`.`devices` (`device_id`)
    ON DELETE CASCADE
    ON UPDATE CASCADE,
  CONSTRAINT `fk_alerts_threshold_rules`
    FOREIGN KEY (`threshold_rules_rule_id`)
    REFERENCES `smart_building_db`.`threshold_rules` (`rule_id`)
    ON DELETE CASCADE
    ON UPDATE CASCADE)
ENGINE = InnoDB
DEFAULT CHARACTER SET = utf8mb4
COLLATE = utf8mb4_0900_ai_ci;
-- -----------------------------------------------------
-- Table `smart_building_db`.`sensor_readings`
-- -----------------------------------------------------
CREATE TABLE IF NOT EXISTS `smart_building_db`.`sensor_readings` (
  `reading_id` INT NOT NULL AUTO_INCREMENT,
  `device_id` INT NOT NULL,
  `metric_type` DECIMAL(10,4) NOT NULL,
  `energy_kwh` DECIMAL(10,4) NOT NULL,
  `recorded_at` TIMESTAMP NOT NULL,
  PRIMARY KEY (`reading_id`),
  INDEX `fk_sensor_readings_devices` (`device_id` ASC)  ,
  CONSTRAINT `fk_sensor_readings_devices`
    FOREIGN KEY (`device_id`)
    REFERENCES `smart_building_db`.`devices` (`device_id`)
    ON DELETE CASCADE
    ON UPDATE CASCADE)
ENGINE = InnoDB
DEFAULT CHARACTER SET = utf8mb4
COLLATE = utf8mb4_0900_ai_ci;


-- -----------------------------------------------------
-- Table `smart_building_db`.`technicians`
-- -----------------------------------------------------
CREATE TABLE IF NOT EXISTS `smart_building_db`.`technicians` (
  `technician_id` INT NOT NULL AUTO_INCREMENT,
  `name` VARCHAR(255) NOT NULL,
  `specialty` VARCHAR(255) NOT NULL,
  `available` TINYINT(1) NOT NULL,
  PRIMARY KEY (`technician_id`))
ENGINE = InnoDB
DEFAULT CHARACTER SET = utf8mb4
COLLATE = utf8mb4_0900_ai_ci;

-- -----------------------------------------------------
-- Table `smart_building_db`.`user`
-- -----------------------------------------------------
CREATE TABLE IF NOT EXISTS `smart_building_db`.`user` (
  `User_id` INT NOT NULL AUTO_INCREMENT,
  `username` VARCHAR(255) NOT NULL,
  `password` VARCHAR(255) NOT NULL,
  `roles` ENUM('ADMIN', 'TECHNICIAN') NOT NULL,
  `technicians_technician_id` INT NULL DEFAULT NULL,
  PRIMARY KEY (`User_id`),
  UNIQUE INDEX `username` (`username` ASC)  ,
  INDEX `fk_user_technicians` (`technicians_technician_id` ASC)  ,
  CONSTRAINT `fk_user_technicians`
    FOREIGN KEY (`technicians_technician_id`)
    REFERENCES `smart_building_db`.`technicians` (`technician_id`)
    ON DELETE SET NULL
    ON UPDATE CASCADE)
ENGINE = InnoDB
DEFAULT CHARACTER SET = utf8mb4
COLLATE = utf8mb4_0900_ai_ci;


-- -----------------------------------------------------
-- Table `smart_building_db`.`work_orders`
-- -----------------------------------------------------
CREATE TABLE IF NOT EXISTS `smart_building_db`.`work_orders` (
  `order_id` INT NOT NULL AUTO_INCREMENT,
  `device_id` INT NOT NULL,
  `technician_id` INT NULL DEFAULT NULL,
  `issue_desc` VARCHAR(255) NOT NULL,
  `status` ENUM('OPEN', 'ASSIGNED') NOT NULL,
  `created_at` TIMESTAMP NOT NULL,
  `closed_at` TIMESTAMP NULL DEFAULT NULL,
  PRIMARY KEY (`order_id`),
  INDEX `fk_work_orders_devices` (`device_id` ASC)  ,
  INDEX `fk_work_orders_technicians` (`technician_id` ASC)  ,
  CONSTRAINT `fk_work_orders_devices`
    FOREIGN KEY (`device_id`)
    REFERENCES `smart_building_db`.`devices` (`device_id`)
    ON DELETE CASCADE
    ON UPDATE CASCADE,
  CONSTRAINT `fk_work_orders_technicians`
    FOREIGN KEY (`technician_id`)
    REFERENCES `smart_building_db`.`technicians` (`technician_id`)
    ON DELETE SET NULL
    ON UPDATE CASCADE)
ENGINE = InnoDB
DEFAULT CHARACTER SET = utf8mb4
COLLATE = utf8mb4_0900_ai_ci;
;
-- ---------------------------------------------------------------------------------- MY QUERIES -----------------------------------------------------------------------------------------------------------------------
-- TECHNICIAN RECORDS----
use smart_building_db;
desc technicians;
insert into technicians (name, specialty, available) values ('Bruce Wayne', 'Electrical', 1),('Barry Allen', 'HVAC', 1),('Victor Stone', 'Sensors', 0);
select*from technicians;

-- USER RECORDS -----
-- users (1)ADMIN(facility manager)  (2)TECHNICAN
-- give technician_id id NULL for ADMIN
desc user;
insert into user (username, password, roles, technicians_technician_id) values ('clark_kent', 'clark123', 'ADMIN', NULL),('diana_prince', 'diana123', 'ADMIN', NULL),('bruce_wayne', 'bruce123', 'TECHNICIAN', 1),('barry_allen', 'barry123', 'TECHNICIAN', 2),('victor_stone', 'victor123', 'TECHNICIAN', 3);

-- BUILDING RECORDS----
INSERT INTO buildings (name, location) VALUES
('Wayne Tower', 'Gotham City'),
('Daily Planet Building', 'Metropolis');
select*from buildings;

-- ZONES RECORDS -----
INSERT INTO zones (building_id, name, tariff_per_kwh) VALUES
(1, 'Batcave Lab', 8.5000),
(1, 'Wayne Main Office', 7.2500),
(2, 'Newsroom Floor', 6.7500);
SELECT*FROM ZONES;

-- DEVICE RECORDS ---------
INSERT INTO devices (zone_id, name, device_type, status) VALUES
(1, 'Lex Power Meter', 'Power Meter', 'ACTIVE'),
(1, 'Freeze Cooling Unit', 'AC Unit', 'FAULTY'),
(2, 'Joker Hall Light', 'Smart Light', 'ACTIVE'),
(3, 'Krypton Air Sensor', 'Air Sensor', 'ACTIVE');


-- THRESHOLD RULES -----------------------
INSERT INTO threshold_rules (device_id, metric_type, min_value, max_value) VALUES
(1, 'Power', 10.0000, 100.0000),
(2, 'Temperature', 16.0000, 26.0000),
(3, 'Brightness', 20.0000, 90.0000),
(4, 'Air Quality', 10.0000, 50.0000);
select*from threshold_rules;


-- SENSOR READING ---------------------
INSERT INTO sensor_readings (device_id, metric_type, energy_kwh, recorded_at) VALUES
(1, 55.0000, 12.5000, '2026-11-30 09:00:00'),
(2, 34.5000, 28.0000, '2026-11-30 09:15:00'),
(3, 60.0000, 3.2000, '2026-11-30 09:30:00'),
(4, 72.0000, 5.4000, '2026-11-30 09:45:00');
select*from sensor_readings;

-- ALERTS RECORDS-------------------
INSERT INTO alerts (device_id, threshold_rules_rule_id, reading_id, message, resolved, created_at) VALUES
(2, 2, 2, 'Freeze Cooling Unit temperature went above 26', 0, '2026-11-30 09:16:00'),
(4, 4, 4, 'Krypton Air Sensor value went above 50', 1, '2026-11-30 09:46:00');
select*from alerts;

-- EORK ORDERS------------------------
INSERT INTO work_orders (device_id, technician_id, issue_desc, status, created_at, closed_at) VALUES
(2, 2, 'Check cooling fan in Freeze Cooling Unit', 'ASSIGNED', '2026-11-30 09:20:00', NULL),
(4, 3, 'Clean filter in Krypton Air Sensor', 'OPEN', '2026-11-30 09:50:00', '2026-11-30 10:30:00');
select*from work_orders;

-- JOINS ---------------------------------------------
-- Full Device Locations
SELECT d.device_id, d.name AS device_name,d.device_type,d.status AS device_status, z.name AS zone_name,z.tariff_per_kwh,b.name AS building_name,b.location
FROM devices d
JOIN zones z ON d.zone_id = z.zone_id
JOIN buildings b ON z.building_id = b.building_id;


-- Active & Unresolved Alerts with Rule Limits and Location
SELECT    a.alert_id,    a.message,    a.resolved,    a.created_at,    d.name AS device_name,    z.name AS zone_name,    b.name AS building_name,    tr.metric_type,    tr.min_value,    tr.max_value
FROM alerts a
JOIN devices d ON a.device_id = d.device_id
JOIN threshold_rules tr ON a.threshold_rules_rule_id = tr.rule_id
JOIN zones z ON d.zone_id = z.zone_id
JOIN buildings b ON z.building_id = b.building_id
WHERE a.resolved = 0;

-- Sensor Readings with Estimated Energy Cost
SELECT    sr.reading_id,    d.name AS device_name,    z.name AS zone_name,    sr.metric_type AS reading_value,    sr.energy_kwh,    z.tariff_per_kwh,
    ROUND(sr.energy_kwh * z.tariff_per_kwh, 2) AS estimated_cost,
    sr.recorded_at
FROM sensor_readings sr
JOIN devices d ON sr.device_id = d.device_id
JOIN zones z ON d.zone_id = z.zone_id;

-- Work Orders with Assigned Technicians and Devices (LEFT JOIN)
SELECT
    wo.order_id,
    wo.issue_desc,
    wo.status AS order_status,
    wo.created_at,
    wo.closed_at,
    d.name AS device_name,
    d.status AS device_status,
    t.name AS technician_name,
    t.specialty
FROM work_orders wo
JOIN devices d ON wo.device_id = d.device_id
LEFT JOIN technicians t ON wo.technician_id = t.technician_id;

-- User Accounts Linked to Technician Profile
SELECT
    u.User_id,
    u.username,
    u.roles,
    t.technician_id,
    t.name AS technician_name,
    t.specialty,
    t.available
FROM `user` u
LEFT JOIN technicians t ON u.technicians_technician_id = t.technician_id;
-- PROCEDURES ----------------------------------------------------------------------------------------------------------------------------------------------------------
--  1.Login 
USE smart_building_db;

DELIMITER $$

DROP PROCEDURE IF EXISTS login$$

CREATE PROCEDURE login(
    IN p_username VARCHAR(100),
    IN p_password VARCHAR(255),
    OUT p_role VARCHAR(50)
)
BEGIN
    DECLARE v_password VARCHAR(255);
    DECLARE v_role VARCHAR(50);
    DECLARE v_is_active BOOLEAN;

    SELECT password, roles, isActive
    INTO v_password, v_role, v_is_active
    FROM `user`
    WHERE username = p_username
    LIMIT 1;

    IF v_password IS NULL OR p_password <> v_password THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Invalid credentials';
    END IF;

    IF COALESCE(v_is_active, FALSE) = FALSE THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'User is disabled';
    END IF;

    SET p_role = v_role;
END$$
DELIMITER ;
 -- 2.SignUp ( NEW ADMIN or NEW TECHNICIAN )
 USE smart_building_db;

DELIMITER $$

DROP PROCEDURE IF EXISTS signup$$

CREATE PROCEDURE signup(
    IN p_username VARCHAR(255),
    IN p_password VARCHAR(255),
    IN p_role VARCHAR(50)
)
BEGIN
    DECLARE v_user_count INT DEFAULT 0;
    DECLARE v_clean_role VARCHAR(50);

    SET v_clean_role = UPPER(TRIM(p_role));

    IF v_clean_role NOT IN ('ADMIN', 'TECHNICIAN') THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Invalid role. Must be ADMIN or TECHNICIAN';
    END IF;

    SELECT COUNT(*)
    INTO v_user_count
    FROM `user`
    WHERE username = p_username;

    IF v_user_count > 0 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Username already exists';
    END IF;

    START TRANSACTION;

    INSERT INTO `user` (username, password, roles, technicians_technician_id, isActive)
    VALUES (p_username, p_password, v_clean_role, NULL, TRUE);

    COMMIT;
END$$
DELIMITER ;

-- 3.log_sensor_reading
USE smart_building_db;

DELIMITER $$

DROP PROCEDURE IF EXISTS log_sensor_reading$$

CREATE PROCEDURE log_sensor_reading(
    IN p_device_id INT,
    IN p_energy_kwh DECIMAL(10, 3),
    IN p_timestamp DATETIME
)
BEGIN
    DECLARE v_device_count INT DEFAULT 0;

    -- Validate device exists
    SELECT COUNT(*)
    INTO v_device_count
    FROM devices
    WHERE device_id = p_device_id;

    IF v_device_count = 0 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Device not found';
    END IF;

    -- Validate non-negative energy reading
    IF p_energy_kwh IS NULL OR p_energy_kwh < 0 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Energy reading must be zero or greater';
    END IF;

    INSERT INTO sensor_readings (device_id, energy_kwh, recorded_at)
    VALUES (p_device_id, p_energy_kwh, COALESCE(p_timestamp, NOW()));
END$$
DELIMITER ;

-- 4.get_device_energy
USE smart_building_db;

DELIMITER $$

DROP PROCEDURE IF EXISTS get_device_energy$$

CREATE PROCEDURE get_device_energy(
    IN p_device_id INT,
    OUT p_total_kwh DECIMAL(12, 3)
)
BEGIN
    DECLARE v_device_count INT DEFAULT 0;

    -- Check if device exists
    SELECT COUNT(*)
    INTO v_device_count
    FROM devices
    WHERE device_id = p_device_id;

    IF v_device_count = 0 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Device not found';
    END IF;

    -- Sum all logged energy_kwh for the device (0 if none yet)
    SELECT COALESCE(SUM(energy_kwh), 0)
    INTO p_total_kwh
    FROM sensor_readings
    WHERE device_id = p_device_id;
END$$
DELIMITER ;

-- 5.get_building_energy
USE smart_building_db;

DELIMITER $$

DROP PROCEDURE IF EXISTS get_building_energy$$

CREATE PROCEDURE get_building_energy()
BEGIN
    SELECT
        b.building_id,
        b.name AS building_name,
        COUNT(DISTINCT d.device_id) AS device_count,
        COALESCE(SUM(sr.energy_kwh), 0) AS total_kwh
    FROM buildings b
    LEFT JOIN zones z
        ON b.building_id = z.building_id
    LEFT JOIN devices d
        ON z.zone_id = d.zone_id
    LEFT JOIN sensor_readings sr
        ON d.device_id = sr.device_id
    GROUP BY b.building_id, b.name
    ORDER BY b.building_id;
END$$
DELIMITER ;

-- 6.assign_work_order
USE smart_building_db;

DELIMITER $$

DROP PROCEDURE IF EXISTS assign_work_order$$

CREATE PROCEDURE assign_work_order(
    IN p_alert_id INT,
    IN p_technician_id INT,
    OUT p_work_order_id INT
)
BEGIN
    DECLARE v_alert_status VARCHAR(50);
    DECLARE v_tech_count INT DEFAULT 0;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    -- Validate alert exists and is still OPEN
    SELECT status
    INTO v_alert_status
    FROM alerts
    WHERE alert_id = p_alert_id
    LIMIT 1;

    IF v_alert_status IS NULL THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Alert not found';
    END IF;

    IF UPPER(TRIM(v_alert_status)) <> 'OPEN' THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Only OPEN alerts can be assigned';
    END IF;

    -- Validate technician exists
    SELECT COUNT(*)
    INTO v_tech_count
    FROM technicians
    WHERE technician_id = p_technician_id;

    IF v_tech_count = 0 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Technician not found';
    END IF;

    START TRANSACTION;

    -- Create work order
    INSERT INTO work_orders (alert_id, technician_id, status, assigned_at)
    VALUES (p_alert_id, p_technician_id, 'ASSIGNED', NOW());

    SET p_work_order_id = LAST_INSERT_ID();

    -- Update alert status so it cannot be double-assigned
    UPDATE alerts
    SET status = 'IN_PROGRESS'
    WHERE alert_id = p_alert_id;

    COMMIT;
END$$
DELIMITER ;

-- 7.complete_work_order
USE smart_building_db;

DELIMITER $$

DROP PROCEDURE IF EXISTS complete_work_order$$

CREATE PROCEDURE complete_work_order(
    IN p_work_order_id INT
)
BEGIN
    DECLARE v_alert_id INT;
    DECLARE v_wo_status VARCHAR(50);

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    -- Fetch work order details
    SELECT alert_id, status
    INTO v_alert_id, v_wo_status
    FROM work_orders
    WHERE work_order_id = p_work_order_id
    LIMIT 1;

    IF v_wo_status IS NULL THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Work order not found';
    END IF;

    IF UPPER(TRIM(v_wo_status)) = 'COMPLETED' THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Work order is already completed';
    END IF;

    START TRANSACTION;

    -- Mark work order completed
    UPDATE work_orders
    SET status = 'COMPLETED',
        completed_at = NOW()
    WHERE work_order_id = p_work_order_id;

    -- Resolve the linked alert
    IF v_alert_id IS NOT NULL THEN
        UPDATE alerts
        SET status = 'RESOLVED'
        WHERE alert_id = v_alert_id;
    END IF;

    COMMIT;
END$$
DELIMITER ;
