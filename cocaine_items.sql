-- HarbuRP_Cocaine: adds three fictional, game-only inventory items (bag / box / stack).
-- Check first that itemids 902-904 are unused:
--   SELECT itemid,title FROM items WHERE itemid IN (902,903,904);
-- If any is occupied, choose free IDs and set drp_coke_item_bag / drp_coke_item_box /
-- drp_coke_item_stack to the same values (in both HarbuRP_Cocaine and HarbuRP_Contraband).
-- These statements are safe to rerun and never delete or overwrite an existing item.
INSERT INTO items (itemid,title,command,description,dropable,give,useup,diedrop,custom_show)
SELECT 902,'Bag of Cocaine','','A bag of fictional cocaine. Game item only; not usable. Made by cooking at a stove; sells to the Shady Buyer for $4,000.',1,1,0,1,''
WHERE NOT EXISTS (SELECT 1 FROM items WHERE itemid=902);

INSERT INTO items (itemid,title,command,description,dropable,give,useup,diedrop,custom_show)
SELECT 903,'Box of Cocaine','','A box of fictional cocaine (worth 4 bags). Game item only; not usable. Sells to the Shady Buyer for $20,000.',1,1,0,1,''
WHERE NOT EXISTS (SELECT 1 FROM items WHERE itemid=903);

INSERT INTO items (itemid,title,command,description,dropable,give,useup,diedrop,custom_show)
SELECT 904,'Stack of Cocaine','','A stack of fictional cocaine (worth 11 bags). Game item only; not usable. Sells to the Shady Buyer for $60,000.',1,1,0,1,''
WHERE NOT EXISTS (SELECT 1 FROM items WHERE itemid=904);
