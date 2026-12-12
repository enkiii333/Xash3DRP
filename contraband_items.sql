-- HarbuRP_Contraband: adds one fictional, game-only inventory item.
-- Check first that itemid 901 is unused: SELECT itemid,title FROM items WHERE itemid=901;
-- If it is occupied, choose a free ID and set drp_contra_itemid to the same value.
-- This statement is safe to rerun and never deletes or overwrites an existing item.
INSERT INTO items (itemid,title,command,description,dropable,give,useup,diedrop,custom_show)
SELECT 901,'Moonpetal Bundle','','A bundle of fictional moonpetal leaf. Game item only; not usable. Mafia can buy it from the Back-Alley Supplier and sell it to the Shady Buyer.',1,1,0,1,''
WHERE NOT EXISTS (SELECT 1 FROM items WHERE itemid=901);