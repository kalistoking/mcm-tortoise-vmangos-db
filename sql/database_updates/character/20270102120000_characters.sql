-- target: character
-- migration: 20270102120000_characters
-- generated: 2027-01-02T12:00:00Z
-- files: InnoDB for the tables trade and mail save in one transaction
-- ==============================================
-- A MyISAM table takes no part in a transaction and keeps its writes when the transaction fails. Rows stay as they are.
ALTER TABLE `characters` ENGINE=InnoDB;
ALTER TABLE `character_inventory` ENGINE=InnoDB;
ALTER TABLE `mail_items` ENGINE=InnoDB;
