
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
