-- Rebuilt minimal HarbuRP schema (inferred from the plugin's queries). Safe to rerun.
-- NOT the original dump: items catalog, gunshop, property doors, npc rows and player data are NOT included.
CREATE DATABASE IF NOT EXISTS harbu;
USE harbu;

CREATE TABLE IF NOT EXISTS money (
  steamid VARCHAR(64) NOT NULL PRIMARY KEY,
  name VARCHAR(64) NOT NULL DEFAULT '',
  password VARCHAR(64) NOT NULL DEFAULT '',
  balance INT NOT NULL DEFAULT 0,
  wallet INT NOT NULL DEFAULT 0,
  items TEXT NOT NULL,
  jail INT NOT NULL DEFAULT 0,
  JobID INT NOT NULL DEFAULT 0,
  JobRight VARCHAR(64) NOT NULL DEFAULT ''
);
CREATE TABLE IF NOT EXISTS jobs (
  JobID INT NOT NULL PRIMARY KEY,
  JobName VARCHAR(64) NOT NULL,
  Salary INT NOT NULL DEFAULT 0,
  Access VARCHAR(64) NOT NULL DEFAULT ''
);
CREATE TABLE IF NOT EXISTS items (
  itemid INT NOT NULL PRIMARY KEY,
  title VARCHAR(64) NOT NULL,
  command VARCHAR(128) NOT NULL DEFAULT '',
  description TEXT NOT NULL,
  dropable INT NOT NULL DEFAULT 1,
  give INT NOT NULL DEFAULT 1,
  useup INT NOT NULL DEFAULT 0,
  diedrop INT NOT NULL DEFAULT 0,
  custom_show VARCHAR(255) NOT NULL DEFAULT ''
);
CREATE TABLE IF NOT EXISTS property (
  doorname VARCHAR(64) NOT NULL PRIMARY KEY,
  building VARCHAR(64) NOT NULL DEFAULT '',
  ownername VARCHAR(64) NOT NULL DEFAULT '',
  ownersteamid VARCHAR(64) NOT NULL DEFAULT '',
  price INT NOT NULL DEFAULT 0,
  access VARCHAR(255) NOT NULL DEFAULT '',
  JobIDKey VARCHAR(64) NOT NULL DEFAULT '',
  fakemsg VARCHAR(255) NOT NULL DEFAULT '',
  locked INT NOT NULL DEFAULT 0,
  profit INT NOT NULL DEFAULT 0
);
CREATE TABLE IF NOT EXISTS npc (
  npcid INT NOT NULL PRIMARY KEY,
  name VARCHAR(64) NOT NULL DEFAULT '',
  x INT NOT NULL DEFAULT 0, y INT NOT NULL DEFAULT 0, z INT NOT NULL DEFAULT 0,
  hardcode INT NOT NULL DEFAULT 0,
  itemids TEXT, quantities TEXT, prices TEXT
);
CREATE TABLE IF NOT EXISTS misc (title VARCHAR(64) NOT NULL PRIMARY KEY, val INT NOT NULL DEFAULT 0);
CREATE TABLE IF NOT EXISTS gunshop (
  weaponid INT NOT NULL PRIMARY KEY,
  name VARCHAR(64) NOT NULL DEFAULT '',
  price INT NOT NULL DEFAULT 0,
  banned INT NOT NULL DEFAULT 0,
  type VARCHAR(32) NOT NULL DEFAULT '',
  bullets INT NOT NULL DEFAULT 0, silencer INT NOT NULL DEFAULT 0, laser INT NOT NULL DEFAULT 0,
  flash INT NOT NULL DEFAULT 0, scope INT NOT NULL DEFAULT 0
);
CREATE TABLE IF NOT EXISTS weapons (
  id INT NOT NULL AUTO_INCREMENT PRIMARY KEY,
  weaponid VARCHAR(16) NOT NULL, clips VARCHAR(16) NOT NULL, flags VARCHAR(16) NOT NULL,
  X FLOAT NOT NULL, Y FLOAT NOT NULL, Z FLOAT NOT NULL
);
CREATE TABLE IF NOT EXISTS prodigy (
  steamid VARCHAR(64) NOT NULL PRIMARY KEY,
  minutes INT NOT NULL DEFAULT 0,
  items TEXT, account VARCHAR(32) NOT NULL DEFAULT '', slots INT NOT NULL DEFAULT 0
);

INSERT IGNORE INTO misc (title,val) VALUES ('BankRob',0);

-- 77 jobs recovered from the table you pasted in chat
INSERT IGNORE INTO jobs (JobID,JobName,Salary,Access) VALUES
(0,'Unemployed',5,''),
(1,'Admin',45,''),
(2,'MCPD Jail Guard',15,''),
(3,'MCPD Explorer',20,''),
(4,'MCPD Officer',30,''),
(5,'MCPD Senior Officer',35,''),
(6,'MCPD Trainer',35,''),
(7,'MCPD Sergeant',35,''),
(8,'MCPD Lieutenant',40,''),
(9,'MCPD Captain',45,''),
(10,'MCPD Deputy Chief',45,''),
(11,'MCPD Chief',50,''),
(30,'Mafia Don',50,''),
(31,'Mafia Consigliere',40,''),
(32,'Mafia Hitman',30,''),
(33,'Mafia Caporegime',35,''),
(34,'Mafia Thug',15,''),
(35,'Mafia Gunman',20,''),
(36,'Mafia Drug Dealer',30,''),
(37,'Mafia Bodyguard',30,''),
(41,'MCMD Trainee',15,''),
(42,'MCMD Doctor',20,''),
(43,'MCMD Surgeon',25,''),
(44,'MCMD Lead Doctor',30,''),
(71,'7/11 Employee',20,''),
(72,'7/11 Clerk',20,''),
(73,'7/11 Guard',20,''),
(80,'Bank Guard',20,''),
(81,'Bank Clerk',20,''),
(82,'Bank Manager',25,''),
(85,'Diner Waiter',20,''),
(86,'Diner Clerk',20,''),
(87,'Diner Chef',20,''),
(90,'Hotel Servant',20,''),
(91,'Hotel Employee',20,''),
(92,'Hotel Manager',25,''),
(101,'Lawyer',20,''),
(102,'Jury',20,''),
(103,'Judge',20,''),
(104,'Priest',20,''),
(105,'Hitman',15,''),
(106,'Cleaner',20,''),
(107,'Phone Seller',20,''),
(108,'Janitor',20,''),
(261,'Guard',15,''),
(262,'Cable Guy',15,''),
(263,'Advertiser',15,''),
(264,'Teacher',15,''),
(265,'Postman',15,''),
(266,'Plumber',15,''),
(267,'Photographer',15,''),
(268,'Pizzaboy',15,''),
(269,'Journalist',15,''),
(270,'Taxi Driver',10,''),
(271,'Hacker',15,''),
(272,'Hobo',15,''),
(273,'Weapons Dealer',15,''),
(274,'Economist',15,''),
(275,'Student',15,''),
(276,'Professor',15,''),
(277,'IT-Specialist',15,''),
(278,'IT-Engineer',15,''),
(279,'Reporter',15,''),
(280,'Personal Assistant',15,''),
(281,'Air Force',15,''),
(282,'Porn Star',20,''),
(283,'n00b',1,''),
(284,'Hippie',15,''),
(285,'Carpenter',15,''),
(286,'Blacksmith',15,''),
(287,'Wannabe Gangster',15,''),
(288,'Violinist',15,''),
(289,'Sailor',15,''),
(290,'Electrician',15,''),
(291,'Builder',20,''),
(292,'Salesman',20,''),
(293,'Bodyguard',30,'');
