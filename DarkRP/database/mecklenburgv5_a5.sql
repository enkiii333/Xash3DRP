/*
MySQL Backup
Source Host:           localhost
Source Server Version: 4.1.21-community-nt
Source Database:       harbu
Date:                  2007.01.03 20:32:50
*/

SET FOREIGN_KEY_CHECKS=0;

#----------------------------
# Table structure for gunshop
#----------------------------
CREATE TABLE `gunshop` (
  `weaponid` int(11) NOT NULL default '0',
  `name` varchar(32) NOT NULL default '',
  `price` int(11) NOT NULL default '0',
  `type` varchar(32) NOT NULL default '',
  `bullets` int(11) NOT NULL default '0',
  `banned` int(11) NOT NULL default '0',
  `silencer` int(11) NOT NULL default '0',
  `laser` int(11) NOT NULL default '0',
  `flash` int(11) NOT NULL default '0',
  `scope` int(11) NOT NULL default '0',
  `maxium` int(11) NOT NULL default '0'
) ;
#----------------------------
# Records for table gunshop
#----------------------------


insert  into gunshop values 
(9, 'Socom Mk-23', 550, 'Pistol', 500, 0, 1, 1, 1, 0, 200), 
(1, 'Glock 18', 1000, 'Pistol', 500, 0, 1, 1, 1, 0, 210), 
(12, 'Desert Eagle', 750, 'Pistol', 500, 0, 1, 1, 0, 1, 70), 
(14, 'Five-seveN', 450, 'Pistol', 500, 0, 1, 1, 1, 0, 200), 
(22, 'Glock 20', 600, 'Pistol', 500, 0, 1, 1, 1, 0, 100), 
(28, 'Ruger Mk-1', 100, 'Pistol', 500, 0, 0, 1, 0, 0, 150), 
(8, 'Akimbo Berettas', 750, 'Pistol', 500, 0, 1, 1, 1, 0, 210), 
(31, 'Raging Bull', 900, 'Pistol', 500, 0, 0, 1, 0, 1, 50), 
(21, 'Golden Colts', 700, 'Pistol', 500, 0, 0, 0, 0, 0, 200), 
(3, 'Mini-UZI', 1000, 'Sub-Machinegun', 500, 0, 1, 0, 0, 0, 210), 
(7, 'HK MP5K', 1500, 'Sub-Machinegun', 500, 0, 1, 1, 1, 1, 210), 
(17, 'Steyr TMP', 1600, 'Sub-Machinegun', 500, 0, 1, 1, 0, 0, 210), 
(23, 'UMP', 2500, 'Sub-Machinegun', 500, 0, 1, 0, 0, 1, 200), 
(6, 'HK MP5SD5', 2600, 'Sub-Machinegun', 500, 0, 0, 1, 1, 1, 210), 
(19, 'HK PDW', 2000, 'Sub-Machinegun', 500, 0, 1, 1, 1, 1, 200), 
(33, 'Sawed off', 800, 'Shotgun', 500, 0, 0, 1, 0, 0, 60), 
(20, 'Spas12', 1000, 'Shotgun', 500, 0, 0, 1, 1, 0, 60), 
(26, 'Mossberg 500', 950, 'Shotgun', 500, 0, 0, 1, 1, 0, 60), 
(4, 'Benelli M3', 1200, 'Shotgun', 500, 0, 0, 1, 1, 1, 60), 
(11, 'Usas12', 2100, 'Shotgun', 500, 0, 0, 1, 1, 0, 60), 
(27, 'M16A4', 2700, 'Rifle', 500, 0, 0, 1, 1, 1, 90), 
(13, 'AK-47', 3500, 'Rifle', 500, 0, 0, 0, 0, 1, 90), 
(5, 'M4A1 Carbine', 3000, 'Rifle', 500, 0, 1, 1, 1, 1, 90), 
(15, 'Steyr Aug', 3300, 'Rifle', 500, 0, 1, 1, 1, 0, 90), 
(32, 'M60', 4000, 'Heavy', 500, 0, 0, 0, 0, 0, 90), 
(18, 'Barret M8', 5000, 'Heavy', 500, 0, 0, 1, 0, 0, 20), 
(25, 'Combat Knife', 25, 'Special', 500, 0, 0, 0, 0, 0, 5), 
(35, 'Seal Knife', 25, 'Special', 500, 0, 0, 0, 0, 0, 10), 
(34, 'Katana', 600, 'Special', 500, 0, 0, 0, 0, 0, 0), 
(24, 'M61 Grenade', 1500, 'Special', 500, 1, 0, 0, 0, 0, 2), 
(30, '', 0, '', 0, 0, 0, 0, 0, 0, 200), 
(16, '', 0, '', 0, 0, 0, 0, 0, 0, 210), 
(10, '', 0, '', 0, 0, 0, 0, 0, 0, 200);
#----------------------------
# Table structure for items
#----------------------------
CREATE TABLE `items` (
  `itemid` int(11) NOT NULL default '0',
  `title` varchar(32) NOT NULL default '',
  `command` varchar(64) NOT NULL default '',
  `description` varchar(255) NOT NULL default '',
  `dropable` int(11) NOT NULL default '1',
  `give` int(11) NOT NULL default '1',
  `useup` int(11) NOT NULL default '1',
  `diedrop` int(11) NOT NULL default '1',
  `custom_show` varchar(255) NOT NULL default ''
) ;
#----------------------------
# Records for table items
#----------------------------


insert  into items values 
(16, 'Caller-ID', '', 'Makes you able to see WHO is calling to your cellphone. Works with N6230 Only.', 1, 1, 1, 0, ''), 
(2, 'ATM Card', 'item_atm <id>', 'Allows you to use ATM\'s around the city.', 1, 1, 0, 0, ''), 
(3, 'Coca-Cola Can', 'item_food <id> \"<itemname>\" 5 <itemid> drink', 'A can of Coca-Cola. It looks very fresh and cold.', 1, 1, 1, 1, ''), 
(4, 'Sprite Can', 'item_food <id> \"<itemname>\" 5 <itemid> drink', 'A can of Sprite. Its a green can with the word Sprite on it.', 1, 1, 1, 1, ''), 
(5, 'Fanta Can', 'item_food <id> \"<itemname>\" 5 <itemid> drink', 'A can of Fanta. It looks very suggary and sweet.', 1, 1, 1, 1, ''), 
(6, 'Spraycan', 'item_spray <id>', 'A Spraycan. You can use this to spray walls.', 1, 1, 0, 1, ''), 
(7, 'First Aid Kit', 'item_aid <id> \"<targetid>\" \"50\" \"30\" \"<itemid>\"', 'A first aid kit. Allows you to heal anything above 30 H.P.', 1, 1, 1, 1, ''), 
(8, 'Marlboro Cigarette', 'item_cigs <id> <itemid> 5 60', 'A Marlboro cigarette. Very fine quality.', 1, 1, 1, 1, ''), 
(15, 'Porridge Bowl', 'item_food <id> \"<itemname>\" 60 <itemid> eat', 'A bowl of some porridge. Very healthy.', 1, 1, 1, 1, ''), 
(9, 'Camel Cigarette', 'item_cigs <id> <itemid> 7 50', 'A Camel cigarette.', 1, 1, 1, 1, ''), 
(10, 'Cuban Cigar', 'item_cigs <id> <itemid> 15 120', 'A cigar ported straight from cuba. Fidel Castro\'s favourite.', 1, 1, 1, 0, ''), 
(11, 'Lighter', 'item_lighter <id>', 'A normal lighter. Can be used once only!', 1, 1, 1, 1, ''), 
(12, 'Zippo Lighter', 'item_lighter <id>', 'A Zippo lighter. Can be used as many times as you want.', 1, 1, 0, 0, ''), 
(13, 'Nokia N-Gage QD', 'item_cellphone <id> 6230', 'A finnish high quality Nokia cellphone. Instant calls.', 1, 1, 0, 0, ''), 
(14, 'Nokia 3510i', 'item_cellphone <id> 3310', 'A crappy Nokia cellphone. Because of its old technology it takes longer to call someone.', 1, 1, 0, 0, ''), 
(17, '$50 Prepaid Card', 'item_prepaid <id> 50', 'A prepaid card. Lets you call for 25mins or send 50 SMS.', 1, 1, 1, 0, ''), 
(18, 'Cell-phone Subscription', '', 'You can call as much as you want. The expenses are automaticly taken off your bank account.', 1, 1, 1, 0, ''), 
(40, 'Soda', 'item_food <id> \"<itemname>\" 5 <itemid> drink', 'A glass of some soda and ice.', 1, 1, 1, 1, ''), 
(41, 'Milk', 'item_food <id> \"<itemname>\" 15 <itemid> drink', 'A cartidge of some fine milk.', 1, 1, 1, 1, ''), 
(42, 'Small Fries', 'item_food <id> \"<itemname>\" 10 <itemid> eat', 'A pack of some small french fries.', 1, 1, 1, 1, ''), 
(43, 'Hotdog', 'item_food <id> \"<itemname>\" 25 <itemid> eat', 'A hotdog with some ketchup and salad inside.', 1, 1, 1, 1, ''), 
(44, 'Pizza', 'item_food <id> \"<itemname>\" 35 <itemid> eat', 'A pizza slice with some cheese and meat on it.', 1, 1, 1, 1, ''), 
(45, 'Hamburger', 'item_food <id> \"<itemname>\" 45 <itemid> eat', 'A fine German hamburger, made with the best ingredients', 1, 1, 1, 1, ''), 
(46, 'Pasta', 'item_food <id> \"<itemname>\" 50 <itemid> eat', 'A bowl of some pasta with meat sauce.', 1, 1, 1, 1, ''), 
(47, 'Steak', 'item_food <id> \"<itemname>\" 65 <itemid> eat', 'A nice dish of some good German meat. Highly recovering.', 1, 1, 1, 1, ''), 
(60, 'Coffee', 'item_food <id> \"<itemname>\" 2 <itemid> drink', 'A cup of some nice normal coffee.', 1, 1, 1, 1, ''), 
(61, 'Cappucino', 'item_food <id> \"<itemname>\" 2 <itemid> drink', 'A cup of some sweet italian irresistable cappucino', 1, 1, 1, 1, ''), 
(62, 'Espresso', 'item_food <id> \"<itemname>\" 2 <itemid> drink', 'A little cup of some very strong coffee.', 1, 1, 1, 1, ''), 
(63, 'Ice Coffee', 'item_food <id> \"<itemname>\" 3 <itemid> drink', 'A bottle of some refreshing coffee drink. Especially for summers.', 1, 1, 1, 1, ''), 
(64, 'Tea', 'item_food <id> \"<itemname>\" 1 <itemid> drink', 'A cup of some fine brittish tea.', 1, 1, 1, 1, ''), 
(65, 'Hot Chocolate', 'item_food <id> \"<itemname>\" 2 <itemid> drink', 'A large cup of some hot choclate.', 1, 1, 1, 1, ''), 
(50, 'Pepsi Can', 'item_food <id> \"<itemname>\" 5 <itemid> drink', 'A can of some trendy pepsi.', 1, 1, 1, 1, ''), 
(51, 'Pepsi Max Can', 'item_food <id> \"<itemname>\" 5 <itemid> drink', 'A can of some tendy pepsi with no sugar.', 1, 1, 1, 1, ''), 
(52, 'Battery Can', 'item_food <id> \"<itemname>\" 20 <itemid> drink', '\"Battery keeps you going\"', 1, 1, 1, 1, ''), 
(70, 'L&M Cigarette', 'item_cigs <id> <itemid> 6 55', 'A L&M cigarette.', 1, 1, 1, 1, ''), 
(80, 'Mars Bar', 'item_food <id> \"<itemname>\" 2 <itemid> eat', 'A choclate bar with some toffe inside.', 1, 1, 1, 1, ''), 
(81, 'Twix Bar', 'item_food <id> \"<itemname>\" 2 <itemid> eat', 'Two choclate stips with some chewy caramel inside.', 1, 1, 1, 1, ''), 
(82, 'Snickers Bar', 'item_food <id> \"<itemname>\" 2 <itemid> eat', 'A choclate bar with some caramel and peanutes inside.', 1, 1, 1, 1, ''), 
(83, 'Bounty Bar', 'item_food <id> \"<itemname>\" 2 <itemid> eat', 'A bar of choclate with some almond inside.', 1, 1, 1, 1, ''), 
(84, 'Chips Bag', 'item_food <id> \"<itemname>\" 8 <itemid> eat', 'A bag of some normal salted potatoe chips.', 1, 1, 1, 1, ''), 
(85, 'Fruit Bar', 'item_food <id> \"<itemname>\" 3 <itemid> eat', 'A more healthy and fruity way to enjoy a snack.', 1, 1, 1, 1, ''), 
(86, 'Bag of Cookies', 'item_food <id> \"<itemname>\" 10 <itemid> eat', 'A big bag with some choclate cookies.', 1, 1, 1, 1, ''), 
(101, 'Carlsberg Beer', 'item_alcohol \"<id>\" \"<itemid>\" \"<itemname>\" \"4.0\" \"1\"', '\"Probably the best beer in the world\"', 1, 1, 1, 1, ''), 
(100, 'Beer', 'item_alcohol \"<id>\" \"<itemid>\" \"<itemname>\" \"5.0\" \"1\"', 'A large glass of some fine American beer.', 1, 1, 1, 1, ''), 
(150, 'Item Insurance', '', 'When you die you wont lose your items.', 1, 1, 0, 1, ''), 
(90, 'Macaroni Box', 'item_food <id> \"<itemname>\" 80 <itemid> eat', 'A square full of macaroni and meat', 1, 1, 1, 1, ''), 
(19, 'Operation Kit', 'item_aid <id> \"<targetid>\" \"100\" \"5\" \"<itemid>\"', 'A operation kit allows MCPD Doctors and higher to heal people with low health.', 1, 1, 1, 1, ''), 
(20, 'Cuff', 'item_cuff <id>', 'Allows MCPD Officers to cuff people.', 1, 1, 1, 0, ''), 
(120, 'Flashbang', 'item_flashbang <id>', 'A flashbang capable of making people around you temporarly blind.', 1, 1, 1, 1, ''), 
(21, 'Phone Book', 'item_phonebook \"<id>\"', 'A list of phone numbers for everyone on the server.', 1, 1, 0, 0, ''), 
(22, 'Lockpick', 'item_picklock \"<id>\" \"<itemid>\"', 'Seems to fit well in a doors lock..', 1, 1, 0, 0, ''), 
(23, 'Door C2', 'item_doorexplode \"<id>\" \"<itemid>\"', 'Set this piece of C2 on a door to blow it up!', 1, 1, 1, 0, ''), 
(102, 'Karjala Beer', 'item_alcohol \"<id>\" \"<itemid>\" \"<itemname>\" \"4.0\" \"1\"', 'A large glass of some strong Finnish beer.', 1, 1, 1, 1, ''), 
(24, 'Cyanide Syringe', 'item_csyringe <id> <targetid> <itemid>', 'A syringe with some cyanide for instant kills', 1, 1, 1, 0, ''), 
(26, 'Tazer', 'item_tazer \"<id>\" \"<itemid>\"', 'An electronic tazer used for shocking abusive people.', 1, 1, 0, 0, ''), 
(25, 'Kami Kaze', 'item_kamikaze \"<id>\" \"<itemid>\"', 'Used to blow yourself up!', 1, 1, 1, 0, ''), 
(27, 'Suicide Pill', 'item_spill \"<id>\"', 'A pill for killing yourself without no harm to the enviorment.', 1, 1, 1, 0, ''), 
(103, 'Finlandia Vodka', 'item_alcohol \"<id>\" \"<itemid>\" \"<itemname>\" \"3.5\" \"2\"', 'A glass of some pure vodka from Finland\'s nature.', 1, 1, 1, 1, ''), 
(104, 'Martini', 'item_alcohol \"<id>\" \"<itemid>\" \"<itemname>\" \"3.0\" \"2\"', 'A glass of martini, shaken not stirred.', 1, 1, 1, 1, ''), 
(105, 'Champagne', 'item_alcohol \"<id>\" \"<itemid>\" \"<itemname>\" \"2.5\" \"2\"', 'A bottle of some Italian champagne.', 1, 1, 1, 1, ''), 
(106, 'F-1 Champagne', 'item_alcohol \"<id>\" \"<itemid>\" \"<itemname>\" \"2.0\" \"3\"', 'A bottle of some expensive F-1 Champagne for the rich.', 1, 1, 1, 1, ''), 
(107, 'L\'a H\'arbu', 'item_alcohol \"<id>\" \"<itemid>\" \"<itemname>\" \"1.0\" \"4\"', 'A bottle of some extremly expensive special kind of wine. Each bottle is manufactured invidually.', 1, 1, 1, 1, ''), 
(180, 'Pistol License', '', 'This license grants the legal usage and purchase of pistols.', 1, 1, 1, 0, ''), 
(181, 'Sub-Machine License', '', 'This license grants the legal usage and purchase of sub-machine guns.', 1, 1, 1, 0, ''), 
(182, 'Shotgun License', '', 'This license grants the legal usage and purchase of shotguns.', 1, 1, 1, 0, ''), 
(183, 'Rifle License', '', 'This license grants the legal usage and purchase of rifles.', 1, 1, 1, 0, ''), 
(184, 'Heavy Weapons License', '', 'This license grants the legal usage and purchase of heavy weapons.', 1, 1, 1, 0, ''), 
(30, 'Phone Hacking Device', '', 'Protects your number from showing in the phonebook and users phones even with caller-ids.', 0, 1, 0, 0, ''), 
(31, 'Rolex Watch', 'item_watch <id> 1', 'Check the time, whenever wherever..', 1, 1, 0, 0, ''), 
(32, 'Watch', 'item_watch <id> 0', 'A normal 20$ shitty plastic watch', 1, 1, 0, 1, ''), 
(33, 'Bandage', 'item_aid <id> \"<targetid>\" \"30\" \"70\" \"<itemid>\"', 'A medical bandage, with added painkillers. Heals from 70HP and up.', 1, 1, 1, 1, ''), 
(110, 'Dyson Beer', 'item_alcohol \"<id>\" \"<itemid>\" \"<itemname>\" \"5.0\" \"1\"', 'A bottle of some nightclub Dyson.', 1, 1, 1, 1, ''), 
(111, 'Cola Rum', '<itemid>\" \"<itemname>\" \"3.0\" \"2\"', 'Cola 2/3, Rum 1/3. A nice umbrella and fruit with it.', 1, 1, 1, 1, ''), 
(112, 'Cocktail', 'item_alcohol \"<id>\" \"<itemid>\" \"<itemname>\" \"2.5\" \"2\"', 'A nice cocktail.. mmm.', 1, 1, 1, 1, ''), 
(113, 'Indie Special', 'item_alcohol \"<id>\" \"<itemid>\" \"<itemname>\" \"4.0\" \"3\"', 'Secret ingredients :)', 1, 1, 1, 1, ''), 
(153, 'Happy Meal', 'item_food <id> \"<itemname>\" 10 <itemid> eat', 'Happy meal. Small Burger, Small Fries, Small Coke and a toy.', 1, 1, 1, 1, ''), 
(151, 'Big Mac', 'item_food <id> \"<itemname>\" 25 <itemid> eat', 'The whole thing.. with a big mac burger..', 1, 1, 1, 1, ''), 
(152, 'McFeast', 'item_food <id> \"<itemname>\" 25 <itemid> eat', 'mmmm..', 1, 1, 1, 1, ''), 
(154, 'Filet-O-Fish', 'item_food <id> \"<itemname>\" 20 <itemid> eat', 'Fish burger, fries, cola.', 1, 1, 1, 1, '');
#----------------------------
# Table structure for itemspawns
#----------------------------
CREATE TABLE `itemspawns` (
  `itemid` int(11) NOT NULL default '0',
  `amount` int(11) NOT NULL default '0',
  `steamid` varchar(32) NOT NULL default '',
  `edittable` varchar(32) NOT NULL default '',
  `JobID` varchar(32) NOT NULL default ''
) ;
#----------------------------
# No records for table itemspawns
#----------------------------

#----------------------------
# Table structure for jobs
#----------------------------
CREATE TABLE `jobs` (
  `JobID` int(11) NOT NULL default '0',
  `JobName` varchar(32) NOT NULL default '',
  `Salary` int(11) NOT NULL default '0',
  `Access` varchar(32) NOT NULL default ''
) ;
#----------------------------
# Records for table jobs
#----------------------------


insert  into jobs values 
(0, 'Unemployed', 5, ''), 
(1, 'Admin', 45, 'a'), 
(2, 'MCPD Jail Guard', 15, 'c'), 
(3, 'MCPD Explorer', 20, 'c'), 
(4, 'MCPD Officer', 30, 'c'), 
(5, 'MCPD Senior Officer', 35, 'c'), 
(6, 'MCPD Trainer', 35, 'c'), 
(8, 'MCPD Lieutenant', 40, 'c'), 
(7, 'MCPD Sergeant', 35, 'c'), 
(9, 'MCPD Captain', 45, 'c'), 
(10, 'MCPD Deputy Chief', 45, 'c'), 
(11, 'MCPD Chief', 50, 'a'), 
(71, '7/11 Employee', 20, 'e'), 
(72, '7/11 Clerk', 20, 'e'), 
(73, '7/11 Guard', 20, 'e'), 
(80, 'Bank Guard', 20, 'e'), 
(81, 'Bank Clerk', 20, 'e'), 
(82, 'Bank Manager', 25, 'a'), 
(85, 'Diner Waiter', 20, 'e'), 
(86, 'Diner Clerk', 20, 'e'), 
(87, 'Diner Chef', 20, 'e'), 
(90, 'Hotel Servant', 20, 'e'), 
(91, 'Hotel Employee', 20, 'e'), 
(92, 'Hotel Manager', 25, 'a'), 
(101, 'Lawyer', 20, 'e'), 
(102, 'Jury', 20, 'e'), 
(103, 'Judge', 20, 'e'), 
(104, 'Priest', 20, 'e'), 
(105, 'Hitman', 15, 'e'), 
(106, 'Cleaner', 20, 'e'), 
(107, 'Phone Seller', 20, 'e'), 
(272, 'Hobo', 15, 'e'), 
(261, 'Guard', 15, 'e'), 
(262, 'Cable Guy', 15, 'e'), 
(263, 'Advertiser', 15, 'e'), 
(264, 'Teacher', 15, 'e'), 
(265, 'Postman', 15, 'e'), 
(266, 'Plumber', 15, 'e'), 
(267, 'Photographer', 15, 'e'), 
(268, 'Pizzaboy', 15, 'e'), 
(269, 'Journalist', 15, 'e'), 
(270, 'Taxi Driver', 10, 'e'), 
(271, 'Hacker', 15, 'e'), 
(274, 'Economist', 15, 'e'), 
(275, 'Student', 15, 'e'), 
(276, 'Professor', 15, 'e'), 
(273, 'Weapons Dealer', 15, 'e'), 
(277, 'IT-Specialist', 15, 'e'), 
(278, 'IT-Engineer', 15, 'e'), 
(279, 'Reporter', 15, 'e'), 
(280, 'Personal Assistant', 15, 'e'), 
(281, 'Air Force', 15, 'e'), 
(108, 'Janitor', 20, 'e'), 
(282, 'Porn Star', 20, 'e'), 
(283, 'n00b', 1, 'e'), 
(284, 'Hippie', 15, 'e'), 
(285, 'Carpenter', 15, 'e'), 
(286, 'Blacksmith', 15, 'e'), 
(287, 'Wannabe Gangster', 15, 'e'), 
(288, 'Violinist', 15, 'e'), 
(289, 'Sailor', 15, 'e'), 
(290, 'Electrician', 15, 'e'), 
(291, 'Builder', 20, 'e'), 
(292, 'Salesman', 20, 'E'), 
(293, 'Bodyguard', 30, 'e'), 
(30, 'Mafia Don', 50, 'b'), 
(31, 'Mafia Consigliere', 40, 'b'), 
(32, 'Mafia Hitman', 30, 'b'), 
(33, 'Mafia Caporegime', 35, 'b'), 
(34, 'Mafia Thug', 15, 'b'), 
(35, 'Mafia Gunman', 20, 'b'), 
(36, 'Mafia Drug Dealer', 30, 'b'), 
(37, 'Mafia Bodyguard', 30, 'b'), 
(41, 'MCMD Trainee', 15, 'm'), 
(42, 'MCMD Doctor', 20, 'm'), 
(43, 'MCMD Surgeon', 25, 'm'), 
(44, 'MCMD Lead Doctor', 30, 'm');
#----------------------------
# Table structure for misc
#----------------------------
CREATE TABLE `misc` (
  `title` varchar(32) NOT NULL default '',
  `str` varchar(32) NOT NULL default '',
  `str2` varchar(32) NOT NULL default '',
  `str3` varchar(32) NOT NULL default '',
  `str4` varchar(32) NOT NULL default '',
  `val` int(11) NOT NULL default '0',
  `val2` int(11) NOT NULL default '0',
  `val3` int(11) NOT NULL default '0',
  `val4` int(11) NOT NULL default '0'
) ;
#----------------------------
# Records for table misc
#----------------------------


insert  into misc values 
('BankRob', '', '', '', '', 0, 0, 0, 0);
#----------------------------
# Table structure for money
#----------------------------
CREATE TABLE `money` (
  `steamid` varchar(32) NOT NULL default '',
  `name` varchar(64) NOT NULL default '',
  `password` varchar(64) NOT NULL default '',
  `balance` int(11) NOT NULL default '50',
  `wallet` int(11) NOT NULL default '0',
  `JobID` int(11) NOT NULL default '0',
  `JobRight` varchar(32) NOT NULL default '0',
  `hunger` int(11) NOT NULL default '0',
  `items` text NOT NULL,
  `pnum` varchar(32) NOT NULL default '',
  `ptime` int(11) NOT NULL default '0',
  `jail` int(11) NOT NULL default '0',
  `vote` int(11) NOT NULL default '0'
) ;
#----------------------------
# No records for table money
#----------------------------

#----------------------------
# Table structure for npc
#----------------------------
CREATE TABLE `npc` (
  `npcid` int(11) NOT NULL default '0',
  `name` varchar(32) NOT NULL default '',
  `itemids` varchar(255) NOT NULL default '',
  `quantities` varchar(255) NOT NULL default '',
  `prices` varchar(255) NOT NULL default '',
  `doorname` varchar(255) NOT NULL default '0',
  `x` int(11) NOT NULL default '0',
  `y` int(11) NOT NULL default '0',
  `z` int(11) NOT NULL default '0',
  `hardcode` int(11) NOT NULL default '0'
) ;
#----------------------------
# Records for table npc
#----------------------------


insert  into npc values 
(1, '7/11 Shopkeeper', '14|13|16|17|18|21|6|32|31|33|150|11|12|9|8|10|3|4|5|30|', '1|1|1|1|1|1|1|1|1|5|1|5|1|20|20|5|1|1|1|1', '99|250|400|45|10|50|5|20|2000|20|20|5|200|20|25|200|2|2|2|40000', '711mngdor2', -2303, 1218, -411, 0), 
(2, 'Diner Chef', '40|41|42|43|44|45|46|47', '1|1|1|1|1|1|1|1', '1|6|2|5|14|10|10|30', 'diner_doorup1', -144, -450, -395, 0), 
(10, 'Coffee Machine', '60|61|62|63|64|65', '1|1|1|1|1|1', '6|10|8|14|4|6', 'diner_doorup1', -219, -432, -395, 0), 
(11, 'Can Machine', '3|4|5|50|51|52', '1|1|1|1|1|1', '8|8|8|8|8|16', '0', -768, 493, 36, 0), 
(12, 'Tobacco Machine', '8|70|9|10|11|12', '20|20|20|5|1|1', '48|44|40|90|8|100', '0', -768, 418, 36, 0), 
(20, 'Bank Employee', '(Hardcoded)', '(Hardcoded)', '(Hardcoded)', 'bank_door_1', 585, -815, -347, 1), 
(21, 'Prodigy', '(Hardcoded)', '(Hardcoded)', '(Hardcoded)', '689', -313, 1126, -411, 2), 
(19, 'Bank Employee #2', '(Hardcoded)', '(Hardcoded)', '(Hardcoded)', 'bank_door_1', 493, -815, -347, 1), 
(15, 'Snack Machine', '80|81|82|83|85|84|86|', '1|1|1|1|1|1|1', '10|10|10|10|20|12|30', '0', -1956, 1874, -347, 0), 
(16, 'Can Machine', '3|4|5|50|51|52', '1|1|1|1|1|1', '8|8|8|8|8|16', '0', -1956, 1951, -347, 0), 
(17, 'Can Machine', '3|4|5|50|51|52', '1|1|1|1|1|1', '8|8|8|8|8|16', '0', 1100, 1471, -379, 0), 
(3, 'Bartender', '100|101|102|103|104|105|106|107', '1|1|1|1|1|1|1|1|1', '15|20|30|40|55|60|60|1000', 'bar_door5', 56, 602, -379, 0), 
(4, 'Bartender #2', '100|101|102|103|104|105|106|107', '1|1|1|1|1|1|1|1|1', '15|20|30|40|55|60|60|1000', 'bar_door5', 56, 564, -379, 0), 
(5, 'Bartender #3', '100|101|102|103|104|105|106|107', '1|1|1|1|1|1|1|1|1', '15|20|30|40|55|60|60|1000', 'bar_door5', 56, 672, -379, 0), 
(22, 'Tobacco Machine', '8|70|9|10|11|12', '20|20|20|5|1|1', '48|44|40|90|8|100', '0', 340, -2036, 292, 0), 
(23, 'Indie Club Employee', '110|111|112|113|107', '1|1|1|1|1', '20|30|50|200|850', 'backdoordclun', -2819, -1054, -440, 0), 
(24, 'Indie Club Employee', '110|111|112|113|107', '1|1|1|1|1', '20|30|50|200|850', 'backdoordclun', -2865, -1054, -440, 0), 
(25, 'Indie Club Employee', '110|111|112|113|107', '1|1|1|1|1', '20|30|50|200|850', 'backdoordclun', -2766, -1054, -440, 0), 
(9, 'Can Machine', '3|4|5|50|51|52', '1|1|1|1|1|1', '8|8|8|8|8|16', '0', -394, 1485, -411, 0), 
(8, 'Tobacco Machine', '8|70|9|10|11|12', '20|20|20|5|1|1', '48|44|40|90|8|100', '0', -401, 1593, -411, 0), 
(7, 'Snack Machine', '80|81|82|83|85|84|86|', '1|1|1|1|1|1|1', '10|10|10|10|20|12|30', '0', -325, 1593, -411, 0), 
(13, 'Electronics Dealer', '14|13|16|22|23|24|25|', '1|1|1|1|2|10|2|', '75|200|300|3000|10000|5000|2000|', '694', -136, 1574, -411, 0), 
(14, 'McDonalds Employee', '153|151|152|154', '1|1|1|1', '20|50|50|50', 'mall_donn', -204, 1508, -216, 0);
#----------------------------
# Table structure for prodigy
#----------------------------
CREATE TABLE `prodigy` (
  `steamid` varchar(32) NOT NULL default '',
  `minutes` int(11) NOT NULL default '0',
  `items` text NOT NULL,
  `account` varchar(32) NOT NULL default '',
  `slots` int(11) NOT NULL default '0'
) ;
#----------------------------
# Records for table prodigy
#----------------------------


insert  into prodigy values 
('STEAM_APPARTMENT_C', 9999, '', 'Permanent', 100), 
('STEAM_APPARTMENT_B', 9999, '', 'Permanent', 100), 
('STEAM_APPARTMENT_A', 9999, '', 'Permanent', 100), 
('STEAM_MCPD', 9999, ' 200|1 203|1', 'Permanent', 100), 
('STEAM_MCMD', 9999, ' 8|49 3|3 44|98 46|77 32|10 21|2 33|9 60|2 2|1 7|3', 'Permanent', 100);
#----------------------------
# Table structure for property
#----------------------------
CREATE TABLE `property` (
  `doorname` varchar(32) NOT NULL default '',
  `building` varchar(32) NOT NULL default '',
  `ownername` varchar(32) NOT NULL default '',
  `ownersteamid` varchar(32) NOT NULL default '',
  `access` text NOT NULL,
  `price` int(11) NOT NULL default '0',
  `locked` int(11) NOT NULL default '0',
  `fakemsg` varchar(32) NOT NULL default '',
  `JobIDKey` varchar(32) NOT NULL default '',
  `profit` int(11) NOT NULL default '0'
) ;
#----------------------------
# Records for table property
#----------------------------


insert  into property values 
('prison_door_main2', 'Mecklenburg Police Department', 'MCPD', 'STEAM_MCPD', '', 0, 0, '', '2-20', 0), 
('124', '', '', '', '', 0, 1, 'prison_door_main2', '', 0), 
('prison_door_hele', '', '', '', '', 0, 1, 'prison_door_main2', '', 0), 
('interigation_door', '', '', '', '', 0, 1, 'prison_door_main2', '', 0), 
('prison_door_3', '', '', '', '', 0, 0, 'prison_door_main2', '', 0), 
('prison_door_2', '', '', '', '', 0, 0, 'prison_door_main2', '', 0), 
('prison_door_1', '', '', '', '', 0, 0, 'prison_door_main2', '', 0), 
('prison_door_4', '', '', '', '', 0, 0, 'prison_door_main2', '', 0), 
('pd_garage', '', '', '', '', 0, 0, 'prison_door_main2', '', 0), 
('ahideout_mcpd_door', 'Hideout I', '', '', '', 100000, 0, '', '', 0), 
('apartmentE', 'Apartment E', '', '', '', 50000, 1, '', '', 0), 
('833', 'Apartment G', '', '', '', 50000, 1, '', '', 0), 
('apartdoora', 'Apartment A', '', '', '', 80000, 1, '', '', 0), 
('54', '', '', '', '', 0, 1, 'apartdoora', '', 0), 
('55', '', '', '', '', 0, 1, 'apartdoora', '', 0), 
('apartdoorb', 'Apartment B', '', '', '', 120000, 1, '', '', 0), 
('scott_idea', '', '', '', '', 0, 0, 'apartdoorb', '', 0), 
('52', '', '', '', '', 0, 1, 'apartdoorb', '', 0), 
('53', '', '', '', '', 0, 1, 'apartdoorb', '', 0), 
('shedroom', 'Little Storage Box', '.', '', '', 25000, 0, '', '', 0), 
('hideout_4', 'Hideout II', '', '', '', 50000, 0, '', '', 0), 
('neo_nazi_1', '', '', '', '', 0, 0, 'hideout_4', '', 0), 
('neo_nazi_2', '', '', '', '', 0, 0, 'hideout_4', '', 0), 
('trapdor', '', '', '', '', 0, 0, 'hideout_4', '', 0), 
('inn_lock2', 'Mecklenburg Medical Department', 'MCMD', '', '', 0, 0, '', '41-46', 0), 
('md_backroom', '', '', '', '', 0, 0, 'inn_lock2', '', 0), 
('md_doors1', '', '', '', '', 0, 0, 'inn_lock2', '', 0), 
('md_doors3', '', '', '', '', 0, 0, 'inn_lock2', '', 0), 
('md_doors2', '', '', '', '', 0, 0, 'inn_lock2', '', 0), 
('md_doors4', '', '', '', '', 0, 0, 'inn_lock2', '', 0), 
('md_chief', '', '', '', '', 0, 0, 'inn_lock2', '', 0), 
('318', '', '', '', '', 0, 1, 'inn_lock2', '', 0), 
('donator_room', 'Band Facility', '', '', '', 75000, 0, '', '', 0), 
('window_hideout_1_door', 'Hideout III', '', '', '', 80000, 0, '', '', 0), 
('bar_door5', 'Bar', '', '', '', 150000, 0, '', '', 375), 
('bardoor1', '', '', '', '', 0, 1, 'bar_door5', '', 0), 
('bar_door3', '', '', '', '', 0, 0, 'bar_door5', '', 0), 
('bar_door4', '', '', '', '', 0, 0, 'bar_door5', '', 0), 
('745', '', '', '', '', 0, 0, 'bar_door5', '', 0), 
('bank_door_1', 'Bank', '', '', '', 150000, 0, '', '', 0), 
('bank_safedoor', '', '', '', '', 0, 0, 'bank_door_1', '', 0), 
('hotelfrtdskdoor', 'Mecklenburg Hotel', '', '', '', 300000, 0, '', '', 0), 
('222', '', '', '', '', 0, 0, 'hotelfrtdskdoor', '', 0), 
('223', '', '', '', '', 0, 0, 'hotelfrtdskdoor', '', 0), 
('hotel_door_a', '', '', '', '', 0, 0, 'hotelfrtdskdoor', '', 0), 
('98', '', '', '', '', 0, 1, 'hotelfrtdskdoor', '', 0), 
('97', '', '', '', '', 0, 1, 'hotelfrtdskdoor', '', 0), 
('hotel_b', '', '', '', '', 0, 0, 'hotelfrtdskdoor', '', 0), 
('432', '', '', '', '', 0, 1, 'hotelfrtdskdoor', '', 0), 
('433', '', '', '', '', 0, 1, 'hotelfrtdskdoor', '', 0), 
('hotel_door_c', '', '', '', '', 0, 0, 'hotelfrtdskdoor', '', 0), 
('439', '', '', '', '', 0, 0, 'hotelfrtdskdoor', '', 0), 
('107', '', '', '', '', 0, 1, 'hotelfrtdskdoor', '', 0), 
('108', '', '', '', '', 0, 1, 'hotelfrtdskdoor', '', 0), 
('hotel_door_d', '', '', '', '', 0, 0, 'hotelfrtdskdoor', '', 0), 
('diner_doorup1', 'Diner', '', '', '', 150000, 0, '', '', 0), 
('diner_doorup2', '', '', '', '', 0, 0, 'diner_doorup1', '', 0), 
('142', '', '', '', '', 0, 0, 'diner_doorup1', '', 0), 
('office_a_door', 'Office A', '', '', '', 80000, 0, '', '', 0), 
('351', '', '', '', '', 0, 1, 'office_a_door', '', 0), 
('489', '', '', '', '', 0, 1, 'office_a_door', '', 0), 
('office_b', 'Office B', '', '', '', 50000, 0, '', '', 0), 
('apartdoorc', 'Apartment C', '', '', '', 160000, 0, '', '', 0), 
('263', '', '', '', '', 0, 1, 'apartdoorc', '', 0), 
('262', '', '', '', '', 0, 1, 'apartdoorc', '', 0), 
('apart_c_arms', '', '', '', '', 0, 0, 'apartdoorc', '', 0), 
('apartdoord', 'Apartment D', '', '', '', 75000, 0, '', '', 0), 
('hideout_3', 'Hideout IV', '', '', '', 100000, 0, '', '', 0), 
('473', '', '', '', '', 0, 1, 'hideout_3', '', 0), 
('chur_confes', 'Church', 'Jesus', '', '', 0, 0, '', '', 0), 
('734', '', '', '', '', 0, 1, 'chur_confes', '', 0), 
('733', '', '', '', '', 0, 0, 'chur_confes', '', 0), 
('house', 'House', '', '', '', 80000, 0, '', '', 0), 
('ricksofficedoors', '1337 Office', '', '', '', 200000, 0, '', '', 0), 
('rick_esc', '', '', '', '', 0, 1, 'ricksofficedoors', '', 0), 
('36', '', '', '', '', 0, 1, 'ricksofficedoors', '', 0), 
('37', '', '', '', '', 0, 1, 'ricksofficedoors', '', 0), 
('510', 'Warebox', '', '', '', 25000, 1, '', '', 0), 
('backdoordclun', 'Indie Club', '', '', '|STEAM_0:0:3849407', 90000, 0, '', '', 0), 
('dancebackward', '', '', '', '', 0, 0, 'backdoordclun', '', 0), 
('682', '', '', '', '', 0, 0, 'backdoordclun', '', 0), 
('683', '', '', '', '', 0, 1, 'backdoordclun', '', 0), 
('armory_door1', 'Gunshop', '', '', '', 3000000, 0, '', '', 0), 
('armory_door2', '', '', '', '', 0, 0, 'armory_door1', '', 0), 
('13', '', '', '', '', 0, 0, 'armory_door1', '', 0), 
('711mngdor2', 'Seven-Eleven 7/11', '', '', '', 150000, 0, '', '', 0), 
('711ownerplace', '', '', '', '', 0, 0, '711mngdor2', '', 0), 
('711lockdoor', '', '', '', '', 0, 0, '711mngdor2', '', 0), 
('625', '', '', '', '', 0, 1, '711mngdor2', '', 0), 
('597', '', '', '', '', 0, 1, '711mngdor2', '', 0), 
('586', '', '', '', '', 0, 0, '711mngdor2', '', 0), 
('587', '', '', '', '', 0, 0, '711mngdor2', '', 0), 
('689', 'Prodigy Storage', '', '', '', 150000, 0, '', '', 0), 
('694', 'Electronics Shop', '', '', '', 80000, 0, '', '', 0), 
('mall_donn', 'McDonalds', '', '', '', 100000, 0, '', '', 10), 
('mall_security', 'Mall Security', '', '', '', 80000, 0, '', '', 0), 
('Office_C', 'Service Office', '', '', '', 80000, 0, '', '', 0), 
('686', '', '', '', '', 0, 0, 'Office_C', '', 0), 
('687', '', '', '', '', 0, 0, 'Office_C', '', 0), 
('prison_door_main', '', '', '', '', 0, 0, 'prison_door_main2', '', 0);
#----------------------------
# Table structure for weapons
#----------------------------
CREATE TABLE `weapons` (
  `weaponid` varchar(32) NOT NULL default '0',
  `clips` varchar(32) NOT NULL default '0',
  `flags` varchar(32) NOT NULL default '0',
  `X` float(11,0) NOT NULL default '0',
  `Y` float(11,0) NOT NULL default '0',
  `Z` float(11,0) NOT NULL default '0'
) ;
#----------------------------
# No records for table weapons
#----------------------------


