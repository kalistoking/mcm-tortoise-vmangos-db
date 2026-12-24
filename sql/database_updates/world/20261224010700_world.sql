-- target: world
-- migration: 20261224010700_world
-- generated: 2026-12-23T18:00:00Z
-- files: default_gossip_options.sql
-- ==============================================
-- FILE: default_gossip_options.sql
-- ==============================================
-- The default gossip menu 0 has no gossip_menu row by design: its options are what every vendor, trainer, innkeeper and so on
-- shows when their own menu has none. Their rows and translations are back. So is the Dimensional Portal template Tortoise has.
INSERT IGNORE INTO `gossip_menu_option` (`menu_id`, `id`, `option_icon`, `option_text`, `option_broadcast_text`, `option_id`, `npc_option_npcflag`, `action_menu_id`, `action_poi_id`, `action_script_id`, `box_coded`, `box_money`, `box_text`, `box_broadcast_text`, `condition_id`) VALUES
('0','0','0','GOSSIP_OPTION_QUESTGIVER','0','2','2','0','0','0','0','0',NULL,'0','0'),
('0','1','1','I want to browse your goods.','3370','3','4','0','0','0','0','0',NULL,'0','0'),
('0','10','9','I wish to join the battle!','10553','12','2048','0','0','0','0','0',NULL,'0','0'),
('0','11','6','GOSSIP_OPTION_AUCTIONEER','0','13','4096','0','0','0','0','0',NULL,'0','0'),
('0','12','0','I wish to stable my pet.','8912','14','8192','0','0','0','0','0',NULL,'0','0'),
('0','13','1','GOSSIP_OPTION_ARMORER','3370','15','16384','0','0','0','0','0',NULL,'0','0'),
('0','14','0','I wish to unlearn my talents.','8271','16','16','0','0','0','0','0',NULL,'0','0'),
('0','15','2','I wish to unlearn my pet\'s skills.','0','17','16','0','0','0','0','0',NULL,'0','0'),
('0','2','2','I need a ride.','3409','4','8','0','0','0','0','0',NULL,'0','0'),
('0','3','3','Train me.','3266','5','16','0','0','0','0','0',NULL,'0','0'),
('0','4','4','Return me to life.','2547','6','32','0','0','0','0','0',NULL,'0','0'),
('0','5','4','GOSSIP_OPTION_SPIRITGUIDE','0','7','64','0','0','0','0','0',NULL,'0','0'),
('0','6','5','Make this inn your home.','2822','8','128','0','0','0','0','0',NULL,'0','0'),
('0','7','6','I would like to check my deposit box.','3398','9','256','0','0','0','0','0',NULL,'0','0'),
('0','8','7','How do I form a guild?','3413','10','512','0','0','0','0','0',NULL,'0','0'),
('0','9','8','I want to create a guild crest.','3415','11','1024','0','0','0','0','0',NULL,'0','0');
INSERT IGNORE INTO `locales_gossip_menu_option` (`menu_id`, `id`, `option_text_loc1`, `option_text_loc2`, `option_text_loc3`, `option_text_loc4`, `option_text_loc5`, `option_text_loc6`, `option_text_loc7`, `option_text_loc8`, `box_text_loc1`, `box_text_loc2`, `box_text_loc3`, `box_text_loc4`, `box_text_loc5`, `box_text_loc6`, `box_text_loc7`, `box_text_loc8`) VALUES
('0','0',NULL,'GOSSIP_OPTION_QUESTGIVER','GOSSIP_OPTION_QUESTGIVER','任务给予者',NULL,NULL,NULL,'GOSSIP_OPTION_QUESTGIVER',NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL),
('0','1',NULL,'Laissez-moi jeter un coup d\'œil sur vos marchandises.','Ich m?chte ein wenig in Euren Waren st?bern.','我想购买你的货物',NULL,NULL,NULL,'Я хочу посмотреть на ваши товары.',NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL),
('0','10',NULL,'Je désire me rendre sur le champ de bataille.','Ich m?chte das Schlachtfeld betreten.','我要进入战场',NULL,NULL,NULL,'Я хочу присоединиться к битве!',NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL),
('0','11',NULL,'Je désire faire une offre.','Zeigt mir eure Auktionen.','我要拍卖',NULL,NULL,NULL,'Аукцион!',NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL),
('0','12',NULL,'Je désire laisser mon familier ici.','Ich h?tte gern einen Platz im Stall für meinen Begleiter.','我要寄存宠物',NULL,NULL,NULL,'Я хочу поставить питомца в это стойло.',NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL),
('0','13',NULL,'GOSSIP_OPTION_ARMORER','GOSSIP_OPTION_ARMORER','我要购买武器',NULL,NULL,NULL,'Позвольте мне взглянуть на ваш товар.',NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL),
('0','14',NULL,'Je voudrais oublier mes talents.','Ich m?chte meine Talente verlernen.','我想遗忘天赋',NULL,NULL,NULL,'Я хочу забыть свои умения.',NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL),
('0','15',NULL,'Je désire que mon familier oublie ses compétences.','GOSSIP_OPTION_OUTDOORPVP','我想遗忘宠物的天赋',NULL,NULL,NULL,'Я хочу, чтобы мой питомец забыл кое-какие навыки.',NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL),
('0','2',NULL,'Je dois voyager.','Ich brauche einen Flug.','我需要一个坐骑',NULL,NULL,NULL,'Мне нужен транспорт.',NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL),
('0','3',NULL,'Je souhaiterais recevoir un entrainement.','Ich ben?tige eine Ausbildung.','训练我',NULL,NULL,NULL,'Обучите меня.',NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL),
('0','4',NULL,'Ramenez-moi à la vie.','GOSSIP_OPTION_SPIRITHEALER','精神治疗',NULL,NULL,NULL,'Верните меня к жизни.',NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL),
('0','5',NULL,'GOSSIP_OPTION_SPIRITGUIDE','GOSSIP_OPTION_SPIRITGUIDE','精神指导',NULL,NULL,NULL,'Верните меня к жизни.',NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL),
('0','6',NULL,'Faites de cette auberge votre foyer.','Ich m?chte dieses Gasthaus zu meinem Heimatort machen.','把这个旅馆设为我的家',NULL,NULL,NULL,'Я хочу остановиться здесь.',NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL),
('0','7',NULL,'Je désire regarder le contenu de mon coffre.','GOSSIP_OPTION_BANKER','银行家',NULL,NULL,NULL,'Я хотел бы проверить свою ячейку.',NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL),
('0','8',NULL,'Comment puis-je former une guilde ?','Wie gründe ich eine Gilde?','我如何建立一个工会？',NULL,NULL,NULL,'Как мне создать гильдию?',NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL),
('0','9',NULL,'Je désire créer une bannière de guilde.','Ich m?chte ein Gilddenwappen herstellen.','我想生成一个工会会徽',NULL,NULL,NULL,'Я хочу нарисовать герб гильдии.',NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL);
INSERT IGNORE INTO `gameobject_template` (`entry`, `patch`, `type`, `displayId`, `name`, `icon`, `faction`, `flags`, `size`, `data0`, `data1`, `data2`, `data3`, `data4`, `data5`, `data6`, `data7`, `data8`, `data9`, `data10`, `data11`, `data12`, `data13`, `data14`, `data15`, `data16`, `data17`, `data18`, `data19`, `data20`, `data21`, `data22`, `data23`, `mingold`, `maxgold`, `script_name`) VALUES
('210287','0','22','1327','Dimensional Portal','','0','0','1','0','0','0','0','0','0','0','0','0','0','0','0','0','0','0','0','0','0','0','0','0','0','0','0','0','0','0');
UPDATE `gameobject_template` SET `script_name` = '' WHERE `entry` = 210287 AND `script_name` = '0';
