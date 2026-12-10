/*M!999999\- enable the sandbox mode */ 

/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!40101 SET NAMES utf8mb4 */;
/*!40103 SET @OLD_TIME_ZONE=@@TIME_ZONE */;
/*!40103 SET TIME_ZONE='+00:00' */;
/*!40014 SET @OLD_UNIQUE_CHECKS=@@UNIQUE_CHECKS, UNIQUE_CHECKS=0 */;
/*!40014 SET @OLD_FOREIGN_KEY_CHECKS=@@FOREIGN_KEY_CHECKS, FOREIGN_KEY_CHECKS=0 */;
/*!40101 SET @OLD_SQL_MODE=@@SQL_MODE, SQL_MODE='NO_AUTO_VALUE_ON_ZERO' */;
/*M!100616 SET @OLD_NOTE_VERBOSITY=@@NOTE_VERBOSITY, NOTE_VERBOSITY=0 */;
DROP TABLE IF EXISTS `events`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `events` (
  `id` int(10) unsigned NOT NULL AUTO_INCREMENT,
  `title` varchar(120) NOT NULL,
  `percent` tinyint(3) unsigned NOT NULL,
  `starts_on` date DEFAULT NULL,
  `ends_on` date DEFAULT NULL,
  `active` tinyint(1) NOT NULL DEFAULT 1,
  `created_at` datetime NOT NULL DEFAULT current_timestamp(),
  PRIMARY KEY (`id`),
  CONSTRAINT `chk_events_percent` CHECK (`percent` between 1 and 90)
) ENGINE=InnoDB AUTO_INCREMENT=3 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

LOCK TABLES `events` WRITE;
/*!40000 ALTER TABLE `events` DISABLE KEYS */;
INSERT INTO `events` VALUES
(1,'Зимовий розпродаж 2026',15,'2026-12-01','2026-12-31',1,'2026-12-10 11:51:07'),
(2,'Чорна пʼятниця',25,'2026-11-23','2026-11-30',1,'2026-12-10 11:51:07');
/*!40000 ALTER TABLE `events` ENABLE KEYS */;
UNLOCK TABLES;
DROP TABLE IF EXISTS `friendships`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `friendships` (
  `id` int(10) unsigned NOT NULL AUTO_INCREMENT,
  `requester_id` int(10) unsigned NOT NULL,
  `addressee_id` int(10) unsigned NOT NULL,
  `status` enum('pending','accepted','declined') NOT NULL DEFAULT 'pending',
  `created_at` datetime NOT NULL DEFAULT current_timestamp(),
  `updated_at` datetime NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_friendship_pair` (`requester_id`,`addressee_id`),
  KEY `idx_friendship_addressee` (`addressee_id`,`status`),
  CONSTRAINT `fk_friendship_addressee` FOREIGN KEY (`addressee_id`) REFERENCES `users` (`id`) ON DELETE CASCADE,
  CONSTRAINT `fk_friendship_requester` FOREIGN KEY (`requester_id`) REFERENCES `users` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

LOCK TABLES `friendships` WRITE;
/*!40000 ALTER TABLE `friendships` DISABLE KEYS */;
/*!40000 ALTER TABLE `friendships` ENABLE KEYS */;
UNLOCK TABLES;
DROP TABLE IF EXISTS `game_about`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `game_about` (
  `id` int(10) unsigned NOT NULL AUTO_INCREMENT,
  `game_id` int(10) unsigned NOT NULL,
  `position` tinyint(3) unsigned NOT NULL DEFAULT 1,
  `text` text NOT NULL,
  PRIMARY KEY (`id`),
  KEY `idx_about_game` (`game_id`,`position`),
  CONSTRAINT `fk_about_game` FOREIGN KEY (`game_id`) REFERENCES `games` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=80 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

LOCK TABLES `game_about` WRITE;
/*!40000 ALTER TABLE `game_about` DISABLE KEYS */;
INSERT INTO `game_about` VALUES
(17,1,1,'The Golden Order has been broken.'),
(18,1,2,'Rise, Tarnished, and be guided by grace to brandish the power of the Elden Ring and become an Elden Lord in the Lands Between.'),
(19,1,3,'In the Lands Between ruled by Queen Marika the Eternal, the Elden Ring, the source of the Erdtree, has been shattered.'),
(20,1,4,'Marika\'s offspring, demigods all, claimed the shards of the Elden Ring known as the Great Runes, and the mad taint of their newfound strength triggered a war: The Shattering. A war that meant abandonment by the Greater Will.'),
(21,1,5,'And now the guidance of grace will be brought to the Tarnished who were spurned by the grace of gold and exiled from the Lands Between. Ye dead who yet live, your grace long lost, follow the path to the Lands Between beyond the foggy sea to stand before the Elden Ring.'),
(22,2,1,'The first-ever sequel from Supergiant Games builds on the best aspects of the original god-like rogue-like dungeon crawler in an all-new, action-packed, endlessly replayable experience rooted in the Underworld of Greek myth and its deep connections to the dawn of witchcraft. BATTLE BEYOND THE UNDERWORLD As the immortal Princess of the Underworld, you\'ll explore a bigger, deeper mythic world, vanquishing the forces of the Titan of Time with the full might of Olympus behind you, in a sweeping story that continually unfolds through your every setback and accomplishment. MASTER WITCHCRAFT AND DARK SORCERY Infuse your legendary weapons of Night with ancient magick, so that none may stand in your way. Become stronger still with powerful Boons from more than a dozen Olympian gods, from Apollo to Zeus. There are nearly limitless ways to build your abilities.'),
(23,3,1,'Discover a city-survival game set 30 years after an apocalyptic blizzard ravaged Earth, transforming our world into a harsh, icy wasteland. In Frostpunk 2, you must face a new deadly threat that appears on the horizon – human nature and its unsatiated thirst for power.'),
(24,4,1,'Cyberpunk 2077 is a science fiction game loosely based on the role-playing game Cyberpunk 2020.'),
(25,4,2,'###Setting The game is set in the year 2077 in a fictional futuristic metropolis Night City in California. In the world of the game, there are developed cybernetic augmentations that enhance people\'s strength, agility, and memory. The city is governed by corporations. Many jobs are taken over by the robots, leaving a lot of people poor and homeless. Night City has a roaring underworld, with black markets, underground surgeons, drug dealers, and street gangs abound.'),
(26,4,3,'###Characters The main protagonist is fully customizable, including his or her sex and appearance, and goes by the nickname V. He or she is an underground mercenary who does “dirty business” for the various contractors. An NPC companion named Jackie joins the protagonist early at the game, and various other companions may join the player on certain missions as the plot demands. However, the game has no parties and no companion system.'),
(27,4,4,'###Gameplay The player controls V from the first person view, with the third-person view used for cutscenes only. The protagonist can travel across the city on feet or using various vehicles, in a manner some observers compared to GTA series. There are many options for the character customization, including three character classes, and a variety of augmentations V can install to enhance his or her abilities.'),
(28,5,1,'Gather your party, and return to the Forgotten Realms in a tale of fellowship and betrayal, sacrifice and survival, and the lure of absolute power.'),
(29,5,2,'Mysterious abilities are awakening inside you, drawn from a Mind Flayer parasite planted in your brain. Resist, and turn darkness against itself. Or embrace corruption, and become ultimate evil.'),
(30,5,3,'From the creators of Divinity: Original Sin 2 comes a next-generation RPG, set in the world of Dungeons and Dragons.'),
(31,5,4,'Choose from a wide selection of D&D races and classes, or play as an origin character with a hand-crafted background. Adventure, loot, battle and romance as you journey through the Forgotten Realms and beyond. Play alone, and select your companions carefully, or as a party of up to four in multiplayer.'),
(32,5,5,'Abducted, infected, lost. You are turning into a monster, but as the corruption inside you grows, so does your power. That power may help you to survive, but there will be a price to pay, and more than any ability, the bonds of trust that you build within your party could be your greatest strength. Caught in a conflict between devils, deities, and sinister otherworldly forces, you will determine the fate of the Forgotten Realms together.'),
(33,5,6,'Forged with the new Divinity 4.0 engine, Baldur’s Gate 3 gives you unprecedented freedom to explore, experiment, and interact with a world that reacts to your choices. A grand, cinematic narrative brings you closer to your characters than ever before, as you venture through our biggest world yet.'),
(34,6,1,'Starfield is the first new universe in 25 years from Bethesda Game Studios, the award-winning creators of The Elder Scrolls V: Skyrim and Fallout 4. In this next generation role-playing game set amongst the stars, create any character you want and explore with unparalleled freedom as you embark on an epic journey to answer humanity’s greatest mystery.'),
(35,6,2,'The year is 2330. Humanity has ventured beyond our solar system, settling new planets, and living as a spacefaring people. From humble beginnings as a space miner, you will join Constellation – the last group of space explorers seeking rare artifacts throughout the galaxy – and navigate the vast expanse of the Settled Systems in Bethesda Game Studios’ biggest and most ambitious game.'),
(36,7,1,'Dark Souls III is the fourth installment in the Dark Souls series, now introducing the players to the world of Lothric, a kingdom which has suffered the fate similar to its counterparts from the previous games, descending from its height to utter darkness. A new tale of dark fantasy offers to create and guide the path of game’s protagonist, the Ashen One, through the dangers of the world before him. Sharing many gameplay similarities with previous installments of the Souls series, Dark Souls III improves at what it is best. These features are the unforgiving difficulty and unique, overwhelming environments. Let alone the soundtracks, allowing players to travel through the familiar locations and encounter new obstacles alike, resulting in a great test of nerves, while also giving the fruit of resolving the secrets and echoes of the past of Dark Souls series. The new changes to the systems of multiplayer, crafting and combat will offer new and experienced players to challenge themselves on the field of battle, and to enhance the playthrough with each consecutive New Game +, where the in-game cycle never indeed ends, allowing for a multitude of different playstyles, and showing different events based on player’s actions.'),
(37,8,1,'Sekiro: Shadows Die Twice is a game about a ninja (or shinobi, as they call it), who is seeking revenge in the Sengoku era Japan.'),
(38,8,2,'###Plot The game is set in the 16th century in a fictionalized version of Japan. The main protagonist is a member of a shinobi clan. A samurai from the rival Ashina clan captured the protagonist\'s master, and the protagonist himself lost his arm trying to protect his leader. However, a sculptor of Buddha statues managed to replace the lost limb with an advanced prosthetic arm. The protagonist accepted a new name, Sekiro, meaning “one-armed wolf”. Now his goal is to avenge his clan and to save his leader from the hands of their enemies.'),
(39,8,3,'###Gameplay The player controls Sekiro from the third person view and navigates the character as he fights multiple enemies. Sekiro: Shadows Die Twice features an innovative combat system that doesn\'t use hit points. Instead, the opponents can be killed with a single precision strike. However, the player has to fight his or her way through the opponent\'s blocks and parries to land the deadly blow. The main character fights with his sword (katana) in the right hand, while his left hand can host a variety of upgrades, such as an ax, a torch, or a shield. The game also emphasizes stealth action. The player has to use a grappling hook to access multiple locations. Sekiro: Shadows Die Twice has no multiplayer.'),
(40,9,1,'Rockstar Games went bigger, since their previous installment of the series. You get the complicated and realistic world-building from Liberty City of GTA4 in the setting of lively and diverse Los Santos, from an old fan favorite GTA San Andreas. 561 different vehicles (including every transport you can operate) and the amount is rising with every update. Simultaneous storytelling from three unique perspectives: Follow Michael, ex-criminal living his life of leisure away from the past, Franklin, a kid that seeks the better future, and Trevor, the exact past Michael is trying to run away from. GTA Online will provide a lot of additional challenge even for the experienced players, coming fresh from the story mode. Now you will have other players around that can help you just as likely as ruin your mission. Every GTA mechanic up to date can be experienced by players through the unique customizable character, and community content paired with the leveling system tends to keep everyone busy and engaged.'),
(41,9,2,'Español Rockstar Games se hizo más grande desde su entrega anterior de la serie. Obtienes la construcción del mundo complicada y realista de Liberty City de GTA4 en el escenario de Los Santos, un viejo favorito de los fans, GTA San Andreas. 561 vehículos diferentes (incluidos todos los transportes que puede operar) y la cantidad aumenta con cada actualización. Narración simultánea desde tres perspectivas únicas: Sigue a Michael, ex-criminal que vive su vida de ocio lejos del pasado, Franklin, un niño que busca un futuro mejor, y Trevor, el pasado exacto del que Michael está tratando de huir. GTA Online proporcionará muchos desafíos adicionales incluso para los jugadores experimentados, recién llegados del modo historia. Ahora tendrás otros jugadores cerca que pueden ayudarte con la misma probabilidad que arruinar tu misión. Los jugadores pueden experimentar todas las mecánicas de GTA actualizadas a través del personaje personalizable único, y el contenido de la comunidad combinado con el sistema de nivelación tiende a mantener a todos ocupados y comprometidos.'),
(42,10,1,'The third game in a series, it holds nothing back from the player. Open world adventures of the renowned monster slayer Geralt of Rivia are now even on a larger scale. Following the source material more accurately, this time Geralt is trying to find the child of the prophecy, Ciri while making a quick coin from various contracts on the side. Great attention to the world building above all creates an immersive story, where your decisions will shape the world around you.'),
(43,10,2,'CD Project Red are infamous for the amount of work they put into their games, and it shows, because aside from classic third-person action RPG base game they provided 2 massive DLCs with unique questlines and 16 smaller DLCs, containing extra quests and items.'),
(44,10,3,'Players praise the game for its atmosphere and a wide open world that finds the balance between fantasy elements and realistic and believable mechanics, and the game deserved numerous awards for every aspect of the game, from music to direction.'),
(45,11,1,'Portal 2 is a first-person puzzle game developed by Valve Corporation and released on April 19, 2011 on Steam, PS3 and Xbox 360. It was published by Valve Corporation in digital form and by Electronic Arts in physical form.'),
(46,11,2,'Its plot directly follows the first game\'s, taking place in the Half-Life universe. You play as Chell, a test subject in a research facility formerly ran by the company Aperture Science, but taken over by an evil AI that turned upon its creators, GladOS. After defeating GladOS at the end of the first game but failing to escape the facility, Chell is woken up from a stasis chamber by an AI personality core, Wheatley, as the unkempt complex is falling apart. As the two attempt to navigate through the ruins and escape, they stumble upon GladOS, and accidentally re-activate her...'),
(47,11,3,'Portal 2\'s core mechanics are very similar to the first game\'s ; the player must make their way through several test chambers which involve puzzles. For this purpose, they possess a Portal Gun, a weapon capable of creating teleportation portals on white surfaces. This seemingly simple mechanic and its subtleties coupled with the many different puzzle elements that can appear in puzzles allows the game to be easy to start playing, yet still feature profound gameplay. The sequel adds several new puzzle elements, such as gel that can render surfaces bouncy or allow you to accelerate when running on them.'),
(48,11,4,'The game is often praised for its gameplay, its memorable dialogue and writing and its aesthetic. Both games in the series are responsible for inspiring most puzzle games succeeding them, particularly first-person puzzle games. The series, its characters and even its items such as the portal gun and the companion cube have become a cultural icon within gaming communities.'),
(49,11,5,'Portal 2 also features a co-op mode where two players take on the roles of robots being led through tests by GladOS, as well as an in-depth level editor.'),
(50,12,1,'Counter-Strike is a multiplayer phenomenon in its simplicity. No complicated narratives to explain the source of the conflict, no futuristic and alien threats, but counter-terrorists against terrorists. Arena shooter at its core, CS:GO provides you with various methods of disposing enemies and reliant on cooperation within the team. During the round of the classical clash mode, you will gradually receive currency to purchase different equipment. Each player can carry a primary weapon, secondary pistol, knife and a set of grenades, which all can change the battle if wielded by the skilled player. Objectives are clear and vary from map to map, from game mode to game mode. Stop the terrorists from planting explosives, stop the counter-terrorist from retrieving the hostages, kill everyone who isn’t you and just perform the best with. CS:GO is one of the major cybersport discipline, which makes playing it more exciting to some players. Aside from purchasing the game, CS:GO is infamous for its loot case system, that requires players to purchase keys, in order to open said cases. Customization items consist of weapon skins, weapon stickers, and sprays that do not affect gameplay and have purely visual value to the player.'),
(51,13,1,'Every single time you click your mouse while holding a gun, you expect bullets to fly and enemies to fall. But here you will try out the FPS game filled with environmental puzzles and engaging story. Silent template for your adventures, Chell, wakes up in a testing facility. She’s a subject of experiments on instant travel device, supervised by snarky and hostile GLaDOS. Players will have to complete the tests, room by room, expecting either reward, freedom or more tests. By using the gun, that shoots portals (Portal-Gun™), players will move blocks, travel great distance quickly and learn about your current situation, which is unraveled through environmental storytelling. What you will be told might be different from what you will see. White environments will guide the player’s portal placement, forcing them to pay attention to the surroundings. Portal creates tension, allowing either solving puzzles at your own leisure or moving quickly, due to the time limit or threats.'),
(52,14,1,'A cinematic revival of the series in its action third person form, Tomb Rider follows Lara in her least experience period of life – her youth. Heavily influenced by Naughty Dog’s “Uncharted”, the game is a mix of everything, from stealth and survival to combat and QTE action scenes. Young Lara Croft arrives on the Yamatai, lost island near Japan, as the leader of the expedition in search of the Yamatai Kingdom, with a diverse team of specialists. But shipwreck postponed the successful arrival and seemingly forgotten island is heavily populated with hostile inhabitants, cultists of Solarii Brotherhood. The game will be graphic at times, especially after failed QTE’s during some of the survival scenes, but overall players will enjoy classic action adventure, reminiscent of the beginning of the series. This game is not a direct sequel or continuation of existing sub-series within the franchise, but a reboot, setting up Tomb Raider to represent modern gaming experience. The game has RPG elements and has a world, which you can explore during the story campaign and after the completion. As well as multiplayer mode, where 2 teams (4 scavengers and 4 survivors) are clashing in 3 game modes while using weapons and environments from the single-player campaign.'),
(53,15,1,'Cooperative survival continues with a different set of characters. New survivors are making their way through 5 campaigns with an added ability to play through the story of the first game as well, using not only expanded arsenal of 20 ranged and 10 melee weapons but improved AI Director. Your surroundings and weather will change; enemy and item placement will differ from map to map, from difficulty to difficulty. New unique special zombies, placed in the unlucky for the player spot, can end your run. High compatibility with community mods will allow you not only to add user-created maps but player models, enemy models, and even in-game music, which will help any player to create the unique experience on top of solid game mechanics. Competitive multiplayer mods from arena survival to a head-on competition with another team of survivors are addictive and, in addition to the campaign, will provide you with hundreds of hours of game content.'),
(54,16,1,'America, 1899. The end of the wild west era has begun as lawmen hunt down the last remaining outlaw gangs. Those who will not surrender or succumb are killed.'),
(55,16,2,'After a robbery goes badly wrong in the western town of Blackwater, Arthur Morgan and the Van der Linde gang are forced to flee. With federal agents and the best bounty hunters in the nation massing on their heels, the gang must rob, steal and fight their way across the rugged heartland of America in order to survive. As deepening internal divisions threaten to tear the gang apart, Arthur must make a choice between his own ideals and loyalty to the gang who raised him.'),
(56,16,3,'From the creators of Grand Theft Auto V and Red Dead Redemption, Red Dead Redemption 2 is an epic tale of life in America at the dawn of the modern age.'),
(57,17,1,'The fifth game in the series, Skyrim takes us on a journey through the coldest region of Cyrodiil. Once again player can traverse the open world RPG armed with various medieval weapons and magic, to become a hero of Nordic legends –Dovahkiin, the Dragonborn. After mandatory character creation players will have to escape not only imprisonment but a fire-breathing dragon. Something Skyrim hasn’t seen in centuries.'),
(58,18,1,'Gordon Freeman became the most popular nameless and voiceless protagonist in gaming history. He is painted as the most famous scientist and a hero within the world of Half-Life, and for a good reason. In the first game he saved the planet from alien invasion, this time, when the invasion is already begun, the world needs his help one more time. And you, as a player, will help this world to survive. This time Gordon arrives in City 17, ravaged and occupied by Combines, where he meets his old Black Mesa friends. What is different, aside from the overall design quality, is the use of Valve’s Source engine that not only expands on the fluidity of character model animations and movement but allows players to interact with a myriad of objects with the advanced and realistic (to an extent) physics. Classic Headcrab Zombies are revamped and have new variants that provide players with different threats. For a story-driven FPS, Half-Life 2 is unique in its plot delivery, and making in-game mechanics feel natural, be it platforming or driving.'),
(59,19,1,'The third game in the series, Bioshock takes the story of the underwater confinement within the lost city of Rapture and takes it in the sky-city of Columbia. Players will follow Booker DeWitt, a private eye with a military past; as he will attempt to wipe his debts with the only skill he’s good at – finding people. Aside from obvious story and style differences, this time Bioshock protagonist has a personality, character, and voice, no longer the protagonist is a silent man, trying to survive. Open and bright level design of Columbia shows industrial colonial America in a seemingly endless carnival. But Bioshock is not famous for its visuals, but for its story. Mystery and creative vision of Irrational Games invite players to uncover the secrets of Columbia’s leader - Zachary Comstock and save Elizabeth, the girl, that’s been locked up in the flying city since her birth. Unique weapons and mechanics of Vigor will make encounters different, helping players to adjust to the new found mobility and hook shot, making fights fast-paced and imaginative.'),
(60,20,1,'Sequel to the 4-player cooperative FPS RPG Borderlands, where the new team of Vault Hunters arrives on the infamous planet Pandora in order to get the riches, hidden inside the Vault, and help to free the planet from the Handsome Jack, President of Hyperion. Clear out the endless waves and groups and marauders with various weapon types and character abilities. Unlike the first game, Borderlands 2 provided DLC not only expanding the world of Pandora with stand-alone story campaigns but adding 2 more characters. Now the main cast consists of Gunzerker Salvador(dual-wields guns at command), Siren Maya (holds and paralyzes the enemy), Commando Axton (summons turrets) and Zer0 the Assasin (invisible sniper ninja). But with the DLC players can try out summoning giant flying robots with Gaige the Mechromancer and Krieg the Psycho. Most of the game charm and popularity of Borderlands 2 comes from the supporting cast and the personalities of the NPC, making this fast-paced shooter with optional cover stand out.'),
(61,21,1,'Interactive storytelling and plot-heavy games gained popularity, and “Life is Strange” arrived as teen mystery adventure. The plot will go through the life of Maxine, a teenager in possession of curious power, allowing her to stop and rewind time, in order to manipulate her surroundings. Max, after the reunion with her friend Chloe, is on the path to uncovering the secrets of Arcadia Bay. Players will have to deal with puzzle solving through the fetch quests, in order to change the world around them. The game puts players in situations, where they’re forced to make a moral choice, going through the decision which may have short-term or long-term consequences. Every choice made by the player will trigger the butterfly effect, surrounding the first playthrough of the game with a lot of emotional struggle, thoughtfully crafted by the developers at Dontnod Entertainment. Life is Strange is third person adventure game, where players might seem just as an observer of the stories, unfolding in front of them.'),
(62,22,1,'FPS with RPG elements, Bioshock invites players to experience horrors of underwater isolation in the city of Rapture, the failed project of the better future. After surviving the plane crash, the protagonist has only one way to go – to the giant lighthouse that opens a way to the underwater utopia. Players will have to unravel the complicated history of Rapture, relying only on themselves, their guns and Plasmids, a mystical substance, that allows it’s user to obtain near magical abilities. The atmosphere of isolation and threat is conveyed through the environmental sounds, subtle electrical buzzing and audio logs, telling the story of societal decay and despair. Players will shape the story, making moral choices along their way, saving Little Sisters or extracting ADAM, the mystical fuel for your abilities. While exploring the underwater city, players will complete missions for the last sane inhabitants of Rapture, while fending off the less fortunate ones.'),
(63,23,1,'It is a new beginning for Kratos. Living as a man outside the shadow of the gods, he ventures into the brutal Norse wilds with his son Atreus, fighting to fulfill a deeply personal quest.'),
(64,23,2,'His vengeance against the Gods of Olympus years behind him, Kratos now lives as a man in the realm of Norse Gods and monsters. It is in this harsh, unforgiving world that he must fight to survive… And teach his son to do the same. This startling reimagining of God of War deconstructs the core elements that defined the series—satisfying combat; breathtaking scale; and a powerful narrative—and fuses them anew.'),
(65,23,3,'Kratos is a father again. As mentor and protector to Atreus, a son determined to earn his respect, he is forced to deal with and control the rage that has long defined him while out in a very dangerous world with his son.'),
(66,23,4,'From the marble and columns of ornate Olympus to the gritty forests, mountains, and caves of Pre-Viking Norse lore, this is a distinctly new realm with its own pantheon of creatures, monsters, and gods. With an added emphasis on discovery and exploration, the world will draw players in to explore every inch of God of War’s breathtakingly threatening landscape—by far the largest in the franchise.'),
(67,23,5,'With an over the shoulder free camera that brings the player closer to the action than ever before, fights in God of War mirror the pantheon of Norse creatures Kratos will face: grand, gritty, and grueling. A new main weapon and new abilities retain the defining spirit of God of War while presenting a vision of violent conflict that forges new ground in the genre'),
(68,24,1,'Destiny 2 is an online multiplayer first-person shooter. You take on the role of a Guardian that needs to protect the last city on Earth from alien invaders. The game follows its predecessor, Destiny. The goal of the game is to return the Light that was stolen from the Guardians by the aliens. Destiny 2 features two main activity types: player versus environment and player versus player. PvE is focused on exploration, story missions interaction with NPCs and side quests. PvP features 4v4 team matches in different modes. The game also allows taking part in group missions, such as three-player strikes and six-player raids. Destiny 2 has a strong RPG aspect that includes character customization and development. There are three classes in the game - Warlock, Hunter, and Titan; they provide different playstyles depending on their specialization and unique abilities. To develop the character you can gain experience points completing the story and side missions.'),
(69,25,1,'The fourth game in the post-apocalyptic action RPG series from Bethesda studious brings players back to the retro-future. After customizing the facial features of the character, players will be admitted to the Vault 111 with their family, and tricked into entering the cryogenic capsule. After the rude awakening after the unknown amount of time has passed, the child is separated from the parents and the loving partner is killed in front of them – the main quest is settled. Now there’s only the giant open world to explore. Fallout 4 introduces the mechanics of settlement building, where players can build their own little town. Gathering material for crafting and building brings more “survival” elements into the old formula. Within their own settlements, players will be able to build all needed utilities, from storage spaces to power armor stations. Visual upgrade from the previous game brings life to what used to be brown wastelands, now filled with details and color.'),
(70,26,1,'This popular 2D puzzle-platformer creates the atmosphere of isolation, where the player alone can guide the nameless protagonist to his destination. Hostile environments and one-hit deaths may seem difficult, but the game implements a fair amount of checkpoints. The monochrome color palette showcases cartoony proportions of every living thing while making lack of details threatening. Limbo shows you exactly what you encounter, but never how it looks.'),
(71,26,2,'Limbo uses the atmosphere and sound design of the horror genre while avoiding tropes of the modern horror games. The overarching theme and unique style compensated for the rather short game with an abrupt ending, making Limbo one of the most impactful games for the genre.'),
(72,26,3,'The simple controls and easy-to-pick-up mechanics help to make a clear distinction, which part of the stage players can interact with, and which part can lead to the quick death. Even though the game is in black and white, this separation is intuitive and natural, so the player would know exactly where to go or what to do.'),
(73,27,1,'The gang is back, and they have bigger and better plans. Objective based cooperative FPS became more complicated. The classic group of Hoxton, Dallas, Chains and Wolf got reinforcement, and now Payday Gang consists of 21 heisters, some of which are based on movie characters or even Youtubers. Players will be able to customize their own private arsenal, their masks, and skills, to complete the missions in their own way, be it stealthy sneak-in or full frontal assault. After completing missions, players will receive EXP points, money and a chance to get a special item that can be a gun modification, mask or a safe containing weapon skins. Payday 2 is a multiplayer game, meaning, that even during offline missions players will be followed by AI characters, whose loadouts, masks and perks can be customized as well. This game has been supported by the developers for many years, and amount of DLC speaks plenty of their dedication to the player base.'),
(74,28,1,'Return of the classic FPS, Doom (2016) acts as a reboot of the series and brings back the Doomslayer, protagonist of the original Doom games. In order to solve the energy crisis, humanity learned to harvest the energy from Hell, and when something went wrong and a demon invasion has started, it’s up to the player to control the Doomslayer and destroy the evil.'),
(75,28,2,'Doom is a fast-paced game that restores the concept of instant health packs and leaves the player against armies of Hell with no cover, no health regeneration, or help from anyone. After damaging monsters enough, they will start glowing, which will allow players to perform glory kills to restore some health. While exploring the levels, players will come across secrets, collectible items, or upgrade points for the weapons and armor. The single-player campaign silent protagonist has a noticeable personality. He gets visibly annoyed and angry in his actions during expository cutscenes and forces his way through the game. Multiplayer maps gather players in Deathmatch/”king-of-the-hill” type game modes, with all the weapons from the single-player campaign.'),
(76,29,1,'TF2 is an objective based arena shooter with unique characters, representing different classes, acting as a staple of casual and competitive gaming for Steam. Dozens of different maps and game modes are trying to keep this game alive, after all the years it was available. Each character has a vast arsenal that can be accessed through completing in-game achievements, randomly receiving them from loot-boxes within the game, crafting them or just buying and trading items on the Steam Market. For players, that\'s not into the direct clash with players from the enemy team, Team Fortress 2 introduced a PvE mode, which is wave defense from the mirrored robotic opponents that have qualities of some of the playable classes. Every update and introduction, made over years, provided a lot of entertainment In the form of comic books an short animated videos, creating and explaining a story behind endless clashes for resources, briefcases or pure domination.'),
(77,30,1,'Terraria is a 2D action adventure sandbox game, where players create a character and gather resources in order to gradually craft stronger weapons and armor. Players create randomly generated maps that contain different locations within it, and by gathering specific resources and triggering special events, players will fight one of the many in-game bosses. Created characters can be played on different maps. The game introduces hundreds of unique items that can be found across the entirety of the map, some of which may not even be encountered. Terraria have many different Biomes and areas with distinct visuals, containing resources and enemies unique to this biome. After gathering materials, players can craft furniture, and build settlements and houses, since after completing events or finding specific items NPCs will start to arrive, and will require player’s protection. Terraria can be played on three difficulties and has a large modding community.'),
(78,31,1,'Every crime story is a story of a search for success. The player will become Niko Bellic, immigrant arriving at the Liberty City to reunite with his cousin Roman and find the man that betrayed him and his army unit fifteen years prior to the events of the game. While protecting his cousin, Niko has to deal with loan sharks, Russian mobsters, and other gangs. After the third game, GTA brought more realism to the player, in order to make the city and its people look more believable. Street vendors on every corner will sell food that replenishes health, bars with playable dart boards, bowling alleys and even comedy clubs and movie theatres. Open world will allow players not only hang out with important NPC in order to receive bonuses and unlocks but taking girls on the dates as well, to help Niko settle. Multiplayer mode allows up to 32 players to explore the copy of the single-player city and initiate multiplayer activities, like races or Deathmatches.'),
(79,32,1,'What used to be an unofficial modded map for the Warcraft 3, ended up being the most budgeted cybersport discipline, gathering millions of people to watch annual international championships. MOBA genre started with the DOTA, Defense of the Ancients, which can be efficiently described as 5 vs 5 top-down action strategy game, during which players are tasked to destroy the enemy core while protecting their own. Players can pick out of the roster of 112 heroes and battle on the single map while taking advantage of field vision, resources and item build that can either make heroes stronger or disable the enemy. DOTA 2 is still active, and receives updates weekly, reshaping metas and refreshing game balance, if by any chance some heroes became unreasonably strong. Each hero has not only a unique set of abilities but is fully customizable, through getting items for heroes after matches of through the trade. Not only heroes but terrain, couriers, that deliver items for you and even match announcers, that can be voiced by heroes, professional casters of just memorable characters from other forms of media.');
/*!40000 ALTER TABLE `game_about` ENABLE KEYS */;
UNLOCK TABLES;
DROP TABLE IF EXISTS `game_features`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `game_features` (
  `id` int(10) unsigned NOT NULL AUTO_INCREMENT,
  `game_id` int(10) unsigned NOT NULL,
  `position` tinyint(3) unsigned NOT NULL DEFAULT 1,
  `text` varchar(190) NOT NULL,
  PRIMARY KEY (`id`),
  KEY `idx_features_game` (`game_id`,`position`),
  CONSTRAINT `fk_features_game` FOREIGN KEY (`game_id`) REFERENCES `games` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=289 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

LOCK TABLES `game_features` WRITE;
/*!40000 ALTER TABLE `game_features` DISABLE KEYS */;
INSERT INTO `game_features` VALUES
(33,1,1,'Одиночна гра'),
(34,1,2,'Мультиплеєр'),
(35,1,3,'Атмосферна гра'),
(36,1,4,'Видатний саундтрек'),
(37,1,5,'Рольова система'),
(38,1,6,'Кооператив'),
(39,1,7,'Відкритий світ'),
(40,1,8,'Вид від третьої особи'),
(41,2,1,'Одиночна гра'),
(42,2,2,'Атмосферна гра'),
(43,2,3,'Рольова система'),
(44,2,4,'Сюжетна гра'),
(45,2,5,'Висока складність'),
(46,2,6,'Жіночий персонаж'),
(47,2,7,'Екшн-RPG'),
(48,2,8,'Ранній доступ'),
(49,3,1,'Одиночна гра'),
(50,3,2,'Атмосферна гра'),
(51,3,3,'Видатний саундтрек'),
(52,3,4,'Хорор'),
(53,3,5,'Виживання'),
(54,3,6,'Насильство'),
(55,3,7,'Майстерня Steam'),
(56,3,8,'Постапокаліпсис'),
(57,4,1,'Одиночна гра'),
(58,4,2,'Атмосферна гра'),
(59,4,3,'Видатний саундтрек'),
(60,4,4,'Рольова система'),
(61,4,5,'Сюжетна гра'),
(62,4,6,'Відкритий світ'),
(63,4,7,'Вид від першої особи'),
(64,4,8,'Наукова фантастика'),
(65,5,1,'Одиночна гра'),
(66,5,2,'Мультиплеєр'),
(67,5,3,'Рольова система'),
(68,5,4,'Кооператив'),
(69,5,5,'Онлайн-кооператив'),
(70,5,6,'Фентезі'),
(71,5,7,'Онлайн-мультиплеєр'),
(72,5,8,'Розділений екран'),
(73,6,1,'Одиночна гра'),
(74,6,2,'Мультиплеєр'),
(75,6,3,'Атмосферна гра'),
(76,6,4,'Рольова система'),
(77,6,5,'Сюжетна гра'),
(78,6,6,'Відкритий світ'),
(79,6,7,'Вид від першої особи'),
(80,6,8,'Вид від третьої особи'),
(81,7,1,'Одиночна гра'),
(82,7,2,'Мультиплеєр'),
(83,7,3,'Атмосферна гра'),
(84,7,4,'Видатний саундтрек'),
(85,7,5,'Рольова система'),
(86,7,6,'Кооператив'),
(87,7,7,'Сюжетна гра'),
(88,7,8,'Відкритий світ'),
(89,8,1,'Одиночна гра'),
(90,8,2,'Атмосферна гра'),
(91,8,3,'Видатний саундтрек'),
(92,8,4,'Рольова система'),
(93,8,5,'Сюжетна гра'),
(94,8,6,'Відкритий світ'),
(95,8,7,'Вид від третьої особи'),
(96,8,8,'Дослідження'),
(97,9,1,'Одиночна гра'),
(98,9,2,'Мультиплеєр'),
(99,9,3,'Атмосферна гра'),
(100,9,4,'Видатний саундтрек'),
(101,9,5,'Рольова система'),
(102,9,6,'Кооператив'),
(103,9,7,'Відкритий світ'),
(104,9,8,'Вид від першої особи'),
(105,10,1,'Одиночна гра'),
(106,10,2,'Атмосферна гра'),
(107,10,3,'Видатний саундтрек'),
(108,10,4,'Рольова система'),
(109,10,5,'Сюжетна гра'),
(110,10,6,'Відкритий світ'),
(111,10,7,'Вид від третьої особи'),
(112,10,8,'Фентезі'),
(113,11,1,'Одиночна гра'),
(114,11,2,'Мультиплеєр'),
(115,11,3,'Атмосферна гра'),
(116,11,4,'Кооператив'),
(117,11,5,'Сюжетна гра'),
(118,11,6,'Вид від першої особи'),
(119,11,7,'Наукова фантастика'),
(120,11,8,'FPS'),
(121,12,1,'Мультиплеєр'),
(122,12,2,'Кооператив'),
(123,12,3,'Вид від першої особи'),
(124,12,4,'FPS'),
(125,12,5,'Онлайн-кооператив'),
(126,12,6,'Tactical'),
(127,12,7,'stats'),
(128,12,8,'Майстерня Steam'),
(129,13,1,'Одиночна гра'),
(130,13,2,'Атмосферна гра'),
(131,13,3,'Видатний саундтрек'),
(132,13,4,'Сюжетна гра'),
(133,13,5,'Вид від першої особи'),
(134,13,6,'Наукова фантастика'),
(135,13,7,'FPS'),
(136,13,8,'Funny'),
(137,14,1,'Одиночна гра'),
(138,14,2,'Мультиплеєр'),
(139,14,3,'Атмосферна гра'),
(140,14,4,'Рольова система'),
(141,14,5,'Вид від третьої особи'),
(142,14,6,'Дослідження'),
(143,14,7,'Classic'),
(144,14,8,'Жіночий персонаж'),
(145,15,1,'Одиночна гра'),
(146,15,2,'Мультиплеєр'),
(147,15,3,'Кооператив'),
(148,15,4,'Вид від першої особи'),
(149,15,5,'Хорор'),
(150,15,6,'FPS'),
(151,15,7,'Онлайн-кооператив'),
(152,15,8,'Gore'),
(153,16,1,'Одиночна гра'),
(154,16,2,'Мультиплеєр'),
(155,16,3,'Атмосферна гра'),
(156,16,4,'Видатний саундтрек'),
(157,16,5,'Кооператив'),
(158,16,6,'Сюжетна гра'),
(159,16,7,'Відкритий світ'),
(160,16,8,'Вид від першої особи'),
(161,17,1,'Одиночна гра'),
(162,17,2,'Атмосферна гра'),
(163,17,3,'Видатний саундтрек'),
(164,17,4,'Рольова система'),
(165,17,5,'Сюжетна гра'),
(166,17,6,'Відкритий світ'),
(167,17,7,'Вид від першої особи'),
(168,17,8,'Вид від третьої особи'),
(169,18,1,'Одиночна гра'),
(170,18,2,'Мультиплеєр'),
(171,18,3,'Атмосферна гра'),
(172,18,4,'Видатний саундтрек'),
(173,18,5,'Сюжетна гра'),
(174,18,6,'Вид від першої особи'),
(175,18,7,'Наукова фантастика'),
(176,18,8,'Хорор'),
(177,19,1,'Одиночна гра'),
(178,19,2,'Атмосферна гра'),
(179,19,3,'Видатний саундтрек'),
(180,19,4,'Рольова система'),
(181,19,5,'Сюжетна гра'),
(182,19,6,'Вид від першої особи'),
(183,19,7,'Наукова фантастика'),
(184,19,8,'FPS'),
(185,20,1,'Одиночна гра'),
(186,20,2,'Мультиплеєр'),
(187,20,3,'Атмосферна гра'),
(188,20,4,'Рольова система'),
(189,20,5,'Кооператив'),
(190,20,6,'Відкритий світ'),
(191,20,7,'Наукова фантастика'),
(192,20,8,'FPS'),
(193,21,1,'Одиночна гра'),
(194,21,2,'Атмосферна гра'),
(195,21,3,'Видатний саундтрек'),
(196,21,4,'Сюжетна гра'),
(197,21,5,'Вид від третьої особи'),
(198,21,6,'Жіночий персонаж'),
(199,21,7,'Dark'),
(200,21,8,'Point & Click'),
(201,22,1,'Одиночна гра'),
(202,22,2,'Атмосферна гра'),
(203,22,3,'Видатний саундтрек'),
(204,22,4,'Рольова система'),
(205,22,5,'Сюжетна гра'),
(206,22,6,'Вид від першої особи'),
(207,22,7,'Наукова фантастика'),
(208,22,8,'Хорор'),
(209,23,1,'Одиночна гра'),
(210,23,2,'Атмосферна гра'),
(211,23,3,'Рольова система'),
(212,23,4,'Сюжетна гра'),
(213,23,5,'Вид від третьої особи'),
(214,23,6,'Фентезі'),
(215,23,7,'Gore'),
(216,23,8,'Дослідження'),
(217,24,1,'Одиночна гра'),
(218,24,2,'Мультиплеєр'),
(219,24,3,'Атмосферна гра'),
(220,24,4,'Видатний саундтрек'),
(221,24,5,'Кооператив'),
(222,24,6,'Відкритий світ'),
(223,24,7,'Вид від першої особи'),
(224,24,8,'Наукова фантастика'),
(225,25,1,'Одиночна гра'),
(226,25,2,'Атмосферна гра'),
(227,25,3,'Видатний саундтрек'),
(228,25,4,'Рольова система'),
(229,25,5,'Сюжетна гра'),
(230,25,6,'Відкритий світ'),
(231,25,7,'Вид від першої особи'),
(232,25,8,'Вид від третьої особи'),
(233,26,1,'Одиночна гра'),
(234,26,2,'Атмосферна гра'),
(235,26,3,'2D'),
(236,26,4,'Хорор'),
(237,26,5,'Висока складність'),
(238,26,6,'Action-Adventure'),
(239,26,7,'Pixel Graphics'),
(240,26,8,'Controller'),
(241,27,1,'Одиночна гра'),
(242,27,2,'Мультиплеєр'),
(243,27,3,'Видатний саундтрек'),
(244,27,4,'Кооператив'),
(245,27,5,'Вид від першої особи'),
(246,27,6,'FPS'),
(247,27,7,'Онлайн-кооператив'),
(248,27,8,'Funny'),
(249,28,1,'Одиночна гра'),
(250,28,2,'Мультиплеєр'),
(251,28,3,'Атмосферна гра'),
(252,28,4,'Видатний саундтрек'),
(253,28,5,'Кооператив'),
(254,28,6,'Вид від першої особи'),
(255,28,7,'Наукова фантастика'),
(256,28,8,'Хорор'),
(257,29,1,'Мультиплеєр'),
(258,29,2,'Кооператив'),
(259,29,3,'Вид від першої особи'),
(260,29,4,'FPS'),
(261,29,5,'Онлайн-кооператив'),
(262,29,6,'Funny'),
(263,29,7,'Comedy'),
(264,29,8,'Free to Play'),
(265,30,1,'Одиночна гра'),
(266,30,2,'Мультиплеєр'),
(267,30,3,'Атмосферна гра'),
(268,30,4,'Рольова система'),
(269,30,5,'Кооператив'),
(270,30,6,'Відкритий світ'),
(271,30,7,'2D'),
(272,30,8,'Онлайн-кооператив'),
(273,31,1,'Одиночна гра'),
(274,31,2,'Мультиплеєр'),
(275,31,3,'Атмосферна гра'),
(276,31,4,'Кооператив'),
(277,31,5,'Відкритий світ'),
(278,31,6,'Вид від третьої особи'),
(279,31,7,'Funny'),
(280,31,8,'Gore'),
(281,32,1,'Мультиплеєр'),
(282,32,2,'Рольова система'),
(283,32,3,'Кооператив'),
(284,32,4,'Онлайн-кооператив'),
(285,32,5,'Фентезі'),
(286,32,6,'Висока складність'),
(287,32,7,'Free to Play'),
(288,32,8,'Екшн-RPG');
/*!40000 ALTER TABLE `game_features` ENABLE KEYS */;
UNLOCK TABLES;
DROP TABLE IF EXISTS `game_requirements`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `game_requirements` (
  `id` int(10) unsigned NOT NULL AUTO_INCREMENT,
  `game_id` int(10) unsigned NOT NULL,
  `kind` enum('min','rec') NOT NULL,
  `position` tinyint(3) unsigned NOT NULL DEFAULT 1,
  `text` varchar(190) NOT NULL,
  PRIMARY KEY (`id`),
  KEY `idx_req_game` (`game_id`,`kind`,`position`),
  CONSTRAINT `fk_req_game` FOREIGN KEY (`game_id`) REFERENCES `games` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=368 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

LOCK TABLES `game_requirements` WRITE;
/*!40000 ALTER TABLE `game_requirements` DISABLE KEYS */;
INSERT INTO `game_requirements` VALUES
(73,1,'min',1,'OS: Windows 10'),
(74,1,'min',2,'Processor: INTEL CORE I5-8400 or AMD RYZEN 3 3300X'),
(75,1,'min',3,'Memory: 12 GB RAM'),
(76,1,'min',4,'Graphics: NVIDIA GEFORCE GTX 1060 3 GB or AMD RADEON RX 580 4 GB'),
(77,1,'min',5,'DirectX: Version 12'),
(78,1,'min',6,'Storage: 60 GB available space'),
(79,1,'min',7,'Sound Card: Windows Compatible Audio Device'),
(80,1,'min',8,'Additional Notes:'),
(81,1,'rec',1,'OS: Windows 10/11'),
(82,1,'rec',2,'Processor: INTEL CORE I7-8700K or AMD RYZEN 5 3600X'),
(83,1,'rec',3,'Memory: 16 GB RAM'),
(84,1,'rec',4,'Graphics: NVIDIA GEFORCE GTX 1070 8 GB or AMD RADEON RX VEGA 56 8 GB'),
(85,1,'rec',5,'DirectX: Version 12'),
(86,1,'rec',6,'Storage: 60 GB available space'),
(87,1,'rec',7,'Sound Card: Windows Compatible Audio Device'),
(88,1,'rec',8,'Additional Notes:'),
(89,2,'min',1,'Requires a 64-bit processor and operating system'),
(90,2,'min',2,'OS: Windows 10 64-bit'),
(91,2,'min',3,'Processor: Dual Core 2.4 GHz'),
(92,2,'min',4,'Memory: 8 GB RAM'),
(93,2,'min',5,'Graphics: GeForce GTX 950, Radeon R7 360, or Intel HD Graphics 630'),
(94,2,'min',6,'Storage: 10 GB available space'),
(95,2,'rec',1,'Requires a 64-bit processor and operating system'),
(96,2,'rec',2,'OS: Windows 10 64-bit'),
(97,2,'rec',3,'Processor: Quad Core 2.4ghz'),
(98,2,'rec',4,'Memory: 16 GB RAM'),
(99,2,'rec',5,'Graphics: GeForce RTX 2060, Radeon RX 5600 XT, or Intel Arc A580'),
(100,2,'rec',6,'Storage: 10 GB available space'),
(101,3,'min',1,'Requires a 64-bit processor and operating system'),
(102,3,'min',2,'OS: Windows 10/11 (64-bit)'),
(103,3,'min',3,'Processor: AMD Ryzen 5 / Intel Core i5 2.5 GHz'),
(104,3,'min',4,'Memory: 8 GB RAM'),
(105,3,'min',5,'Graphics: AMD RX 550 4 GB VRAM / NVIDIA GTX 1050Ti 4 GB VRAM / INTEL ARC A310 4GB VRAM'),
(106,3,'min',6,'DirectX: Version 12'),
(107,3,'min',7,'Storage: 30 GB available space'),
(108,3,'min',8,'Additional Notes: SSD required.'),
(109,3,'rec',1,'Requires a 64-bit processor and operating system'),
(110,3,'rec',2,'OS: Windows 10/11 (64-bit)'),
(111,3,'rec',3,'Processor: AMD Ryzen 7 / Intel Core i7 2.8 GHz'),
(112,3,'rec',4,'Memory: 16 GB RAM'),
(113,3,'rec',5,'Graphics: AMD RX 5700 8 GB VRAM / NVIDIA 2060 Super RTX 8 GB VRAM / INTEL ARC A770 8GB VRAM'),
(114,3,'rec',6,'DirectX: Version 12'),
(115,3,'rec',7,'Storage: 30 GB available space'),
(116,3,'rec',8,'Additional Notes: SSD required.'),
(117,4,'min',1,'OS: Windows 7 or 10 (64-bit)'),
(118,4,'min',2,'CPU: Intel Core i5-3570K or AMD FX-8310'),
(119,4,'min',3,'RAM: 8GB'),
(120,4,'min',4,'GPU: Nvidia GeForce GTX 780 3GB or AMD Radeon RX 470'),
(121,4,'min',5,'VRAM: 3GB'),
(122,4,'min',6,'Direct X: Version 12'),
(123,4,'min',7,'Available Storage Space: 70GB HDD'),
(124,4,'min',8,'GFX Setting Game Can Be Played On: Low'),
(125,4,'rec',1,'OS: Windows 10 (64-bit)'),
(126,4,'rec',2,'CPU: Intel Core i7-4790 or AMD Ryzen 3 3200G'),
(127,4,'rec',3,'RAM: 12GB'),
(128,4,'rec',4,'GPU: Nvidia GeForce GTX 1060 6GB, a GTX 1660 Super, or AMD Radeon RX 590'),
(129,4,'rec',5,'VRAM: 6GB'),
(130,4,'rec',6,'Direct X: Version 12'),
(131,4,'rec',7,'Available Storage Space: 70GB SSD'),
(132,4,'rec',8,'GFX Setting Game Can Be Played On: High'),
(133,5,'min',1,'Requires a 64-bit processor and operating system'),
(134,5,'min',2,'OS: Windows 7 SP1 64-bit'),
(135,5,'min',3,'Processor: Intel i5-4690 / AMD FX 4350'),
(136,5,'min',4,'Memory: 8 GB RAM'),
(137,5,'min',5,'Graphics: Nvidia GTX 780 / AMD Radeon R9 280X'),
(138,5,'min',6,'DirectX: Version 11'),
(139,5,'min',7,'Storage: 150 GB available space'),
(140,5,'min',8,'Additional Notes: Default API is Vulkan 1.1. Directx11 API also provided. The minimum requirements might decrease over the course of Early Access, as performance improves.'),
(141,5,'rec',1,'Requires a 64-bit processor and operating system'),
(142,5,'rec',2,'OS: Windows 10 64-bit'),
(143,5,'rec',3,'Processor: Intel i7 4770k / AMD Ryzen 5 1500X'),
(144,5,'rec',4,'Memory: 16 GB RAM'),
(145,5,'rec',5,'Graphics: Nvidia GTX 1060 6GB / AMD RX580'),
(146,5,'rec',6,'DirectX: Version 11'),
(147,5,'rec',7,'Storage: 150 GB available space'),
(148,5,'rec',8,'Additional Notes: Default API is Vulkan 1.1. Directx11 API also provided. The recommended requirements might decrease over the course of Early Access, as performance improves.'),
(149,6,'min',1,'OS: Windows 10 version 21H1 (10.0.19043)'),
(150,6,'min',2,'Processor: AMD Ryzen 5 2600X, Intel Core i7-6800K'),
(151,6,'min',3,'Memory: 16 GB RAM'),
(152,6,'min',4,'Graphics: AMD Radeon RX 5700, NVIDIA GeForce 1070 Ti'),
(153,6,'min',5,'DirectX: Version 12'),
(154,6,'min',6,'Storage: 125 GB available space'),
(155,6,'min',7,'Additional Notes: SSD Required'),
(156,6,'rec',1,'OS: Windows 10/11 with updates'),
(157,6,'rec',2,'Processor: AMD Ryzen 5 3600X, Intel i5-10600K'),
(158,6,'rec',3,'Memory: 16 GB RAM'),
(159,6,'rec',4,'Graphics: AMD Radeon RX 6800 XT, NVIDIA GeForce RTX 2080'),
(160,6,'rec',5,'DirectX: Version 12'),
(161,6,'rec',6,'Network: Broadband Internet connection'),
(162,6,'rec',7,'Storage: 125 GB available space'),
(163,6,'rec',8,'Additional Notes: SSD Required'),
(164,7,'min',1,'OS: Windows 7 SP1 64bit, Windows 8.1 64bit Windows 10 64bit'),
(165,7,'min',2,'Processor: Intel Core i3-2100 / AMD® FX-6300'),
(166,7,'min',3,'Memory: 4 GB RAM'),
(167,7,'min',4,'Graphics: NVIDIA® GeForce GTX 750 Ti / ATI Radeon HD 7950'),
(168,7,'min',5,'DirectX: Version 11'),
(169,7,'min',6,'Network: Broadband Internet connection'),
(170,7,'min',7,'Storage: 25 GB available space'),
(171,7,'min',8,'Sound Card: DirectX 11 sound device'),
(172,7,'rec',1,'OS: Windows 7 SP1 64bit, Windows 8.1 64bit Windows 10 64bit'),
(173,7,'rec',2,'Processor: Intel Core i7-3770 / AMD® FX-8350'),
(174,7,'rec',3,'Memory: 8 GB RAM'),
(175,7,'rec',4,'Graphics: NVIDIA® GeForce GTX 970 / ATI Radeon R9 series'),
(176,7,'rec',5,'DirectX: Version 11'),
(177,7,'rec',6,'Network: Broadband Internet connection'),
(178,7,'rec',7,'Storage: 25 GB available space'),
(179,7,'rec',8,'Sound Card: DirectX 11 sound device'),
(180,9,'min',1,'Minimum:OS: Windows 10 64 Bit, Windows 8.1 64 Bit, Windows 8 64 Bit, Windows 7 64 Bit Service Pack 1, Windows Vista 64 Bit Service Pack 2* (*NVIDIA video card recommended if running Vista OS'),
(181,9,'rec',1,'Recommended:OS: Windows 10 64 Bit, Windows 8.1 64 Bit, Windows 8 64 Bit, Windows 7 64 Bit Service Pack 1Processor: Intel Core i5 3470 @ 3.2GHz (4 CPUs) / AMD X8 FX-8350 @ 4GHz (8 CPUs)Memory'),
(182,12,'min',1,'OS: Windows® 7/Vista/XP'),
(183,12,'min',2,'Processor: Intel® Core™ 2 Duo E6600 or AMD Phenom™ X3 8750 processor or better'),
(184,12,'min',3,'Memory: 2 GB RAM'),
(185,12,'min',4,'Graphics: Video card must be 256 MB or more and should be a DirectX 9-compatible with support for Pixel Shader 3.0'),
(186,12,'min',5,'DirectX: Version 9.0c'),
(187,12,'min',6,'Storage: 15 GB available space'),
(188,13,'min',1,'Minimum: 1.7 GHz Processor, 512MB RAM, DirectX&reg; 8.1 level Graphics Card (Requires support for SSE), Windows&reg; 7 (32/64-bit)/Vista/XP, Mouse, Keyboard, Internet Connection'),
(189,13,'min',2,'Recommended: Pentium 4 processor (3.0GHz, or better), 1GB RAM, DirectX&reg; 9 level Graphics Card, Windows&reg; 7 (32/64-bit)/Vista/XP, Mouse, Keyboard, Internet Connection'),
(190,14,'min',1,'OS:Windows XP / Windows Vista / Windows 7'),
(191,14,'min',2,'Processor:1.8 GHz Processor'),
(192,14,'min',3,'Memory:512 MB RAM'),
(193,14,'min',4,'Graphics:3D graphics card compatible with DirectX 9'),
(194,14,'min',5,'DirectX®:9.0'),
(195,14,'min',6,'Hard Drive:2 GB HD space'),
(196,15,'min',1,'OS: Windows® 7 32/64-bit / Vista 32/64 / XP'),
(197,15,'min',2,'Processor: Pentium 4 3.0GHz'),
(198,15,'min',3,'Memory: 2 GB RAM'),
(199,15,'min',4,'Graphics: Video card with 128 MB, Shader model 2.0. ATI X800, NVidia 6600 or better'),
(200,15,'min',5,'DirectX: Version 9.0c'),
(201,15,'min',6,'Storage: 13 GB available space'),
(202,15,'min',7,'Sound Card: DirectX 9.0c compatible sound card'),
(203,15,'rec',1,'OS: Windows® 7 32/64-bit / Vista 32/64 / XP'),
(204,15,'rec',2,'Processor: Intel core 2 duo 2.4GHz'),
(205,15,'rec',3,'Memory: 2 GB RAM'),
(206,15,'rec',4,'Graphics: Video Card Shader model 3.0. NVidia 7600, ATI X1600 or better'),
(207,15,'rec',5,'DirectX: Version 9.0c'),
(208,15,'rec',6,'Storage: 13 GB available space'),
(209,15,'rec',7,'Sound Card: DirectX 9.0c compatible sound card'),
(210,16,'min',1,'Requires a 64-bit processor and operating system'),
(211,16,'min',2,'OS: Windows 7 - Service Pack 1 (6.1.7601)'),
(212,16,'min',3,'Processor: Intel® Core™ i5-2500K / AMD FX-6300'),
(213,16,'min',4,'Memory: 8 GB RAM'),
(214,16,'min',5,'Graphics: Nvidia GeForce GTX 770 2GB / AMD Radeon R9 280 3GB'),
(215,16,'min',6,'Network: Broadband Internet connection'),
(216,16,'min',7,'Storage: 150 GB available space'),
(217,16,'min',8,'Sound Card: Direct X Compatible'),
(218,16,'rec',1,'Requires a 64-bit processor and operating system'),
(219,16,'rec',2,'OS: Windows 10 - April 2018 Update (v1803)'),
(220,16,'rec',3,'Processor: Intel® Core™ i7-4770K / AMD Ryzen 5 1500X'),
(221,16,'rec',4,'Memory: 12 GB RAM'),
(222,16,'rec',5,'Graphics: Nvidia GeForce GTX 1060 6GB / AMD Radeon RX 480 4GB'),
(223,16,'rec',6,'Network: Broadband Internet connection'),
(224,16,'rec',7,'Storage: 150 GB available space'),
(225,16,'rec',8,'Sound Card: Direct X Compatible'),
(226,17,'min',1,'OS: Windows 7/Vista/XP PC (32 or 64 bit)'),
(227,17,'min',2,'Processor: Dual Core 2.0GHz or equivalent processor'),
(228,17,'min',3,'Memory: 2GB System RAM'),
(229,17,'min',4,'Hard Disk Space: 6GB free HDD Space'),
(230,17,'min',5,'Video Card: Direct X 9.0c compliant video card with 512 MB of RAM'),
(231,17,'min',6,'Sound: DirectX compatible sound card'),
(232,17,'rec',1,'Processor: Quad-core Intel or AMD CPU'),
(233,17,'rec',2,'Memory: 4GB System RAM'),
(234,17,'rec',3,'Video Card: DirectX 9.0c compatible NVIDIA or AMD ATI video card with 1GB of RAM (Nvidia GeForce GTX 260 or higher; ATI Radeon 4890 or higher)'),
(235,18,'min',1,'OS: Windows 7, Vista, XP'),
(236,18,'min',2,'Processor: 1.7 Ghz'),
(237,18,'min',3,'Memory: 512 MB RAM'),
(238,18,'min',4,'Graphics: DirectX 8.1 level Graphics Card (requires support for SSE)'),
(239,18,'min',5,'Storage: 6500 MB available space'),
(240,19,'min',1,'OS: Windows Vista Service Pack 2 32-bit'),
(241,19,'min',2,'Processor: Intel Core 2 DUO 2.4 GHz / AMD Athlon X2 2.7 GHz'),
(242,19,'min',3,'Memory: 2GB'),
(243,19,'min',4,'Hard Disk Space: 20 GB free'),
(244,19,'min',5,'Video Card: DirectX10 Compatible ATI Radeon HD 3870 / NVIDIA 8800 GT / Intel HD 3000 Integrated Graphics'),
(245,19,'min',6,'Video Card Memory: 512 MB'),
(246,19,'min',7,'Sound: DirectX Compatible'),
(247,19,'rec',1,'OS: Windows 7 Service Pack 1 64-bit'),
(248,19,'rec',2,'Processor: Quad Core Processor'),
(249,19,'rec',3,'Memory: 4GB'),
(250,19,'rec',4,'Hard Disk Space: 30 GB free'),
(251,19,'rec',5,'Video Card: DirectX11 Compatible, AMD Radeon HD 6950 / NVIDIA GeForce GTX 560'),
(252,19,'rec',6,'Video Card Memory: 1024 MB'),
(253,19,'rec',7,'Sound: DirectX Compatible'),
(254,20,'min',1,'OS: Windows XP SP3'),
(255,20,'min',2,'Processor: 2.4 GHz Dual Core Processor'),
(256,20,'min',3,'Memory: 2 GB(XP)/ 2 GB(Vista)'),
(257,20,'min',4,'Hard Disk Space: 13 GB free'),
(258,20,'min',5,'Video Memory: 256 MB'),
(259,20,'min',6,'Video Card: NVIDIA GeForce 8500 /ATI Radeon HD 2600'),
(260,20,'min',7,'Sound: DirectX 9.0c Compatible'),
(261,20,'min',8,'Other Requirements:Initial installation requires one-time internet connection for Steam authentication; software installations required (included with the game) include Steam Client, DirectX'),
(262,20,'rec',1,'OS: Windows XP SP3/Vista/Win 7'),
(263,20,'rec',2,'Processor: 2.3 GHz Quad Core processor'),
(264,20,'rec',3,'Memory: 2 GB'),
(265,20,'rec',4,'Hard Disk Space: 20 GB free'),
(266,20,'rec',5,'Video Memory: 512MB'),
(267,20,'rec',6,'Video Card: NVIDIA GeForce GTX 560 / ATI Radeon HD 5850'),
(268,20,'rec',7,'Sound: DirectX 9.0c Compatible'),
(269,20,'rec',8,'Other Requirements:Initial installation requires one-time internet connection for Steam authentication; software installations required (included with the game) include Steam Client, DirectX'),
(270,22,'min',1,'Minimum: Operating System: Windows XP (with Service Pack 2) or Windows Vista'),
(271,22,'min',2,'CPU: Intel single-core Pentium 4 processor at 2.4GHz'),
(272,22,'min',3,'RAM: 1 GB'),
(273,22,'min',4,'Video Card: Direct X 9.0c compliant video card with 128MB RAM and Pixel Shader 3.0 (NVIDIA 6600 or better/ATI X1300 or better, excluding ATI X1550)'),
(274,22,'min',5,'Sound Card: 100% direct X 9.0c compatible sound card'),
(275,22,'min',6,'Hard Drive Space: 8GB'),
(276,22,'min',7,'Game requires Internet connection for activation'),
(277,22,'rec',1,'Recommended: CPU: Intel Core 2 Duo processor'),
(278,22,'rec',2,'RAM: 2GB'),
(279,22,'rec',3,'Video Card: DX 9 - Direct X 9.0c compliant video card with 512 MB RAM and Pixel Shader 3.0 (NVIDIA GeForce 7900 GT or better), DX 10 - NVIDIA GeForce 8600 or better'),
(280,22,'rec',4,'Sound Card: SoundBlaster(r) X-Fi(tm) series (optimized foruse with Creative Labs EAX ADVANCED HD 4.0 or EAX ADVANCED HD 5.0 compatible sound cards)'),
(281,23,'min',1,'Requires a 64-bit processor and operating system'),
(282,23,'min',2,'OS: Windows 10 64-bit'),
(283,23,'min',3,'Processor: Intel i5-2500k (4 core 3.3 GHz) or AMD Ryzen 3 1200 (4 core 3.1 GHz)'),
(284,23,'min',4,'Memory: 8 GB RAM'),
(285,23,'min',5,'Graphics: NVIDIA GTX 960 (4 GB) or AMD R9 290X (4 GB)'),
(286,23,'min',6,'DirectX: Version 11'),
(287,23,'min',7,'Storage: 70 GB available space'),
(288,23,'min',8,'Additional Notes: DirectX feature level 11_1 required'),
(289,23,'rec',1,'Requires a 64-bit processor and operating system'),
(290,23,'rec',2,'OS: Windows 10 64-bit'),
(291,23,'rec',3,'Processor: Intel i5-6600k (4 core 3.5 GHz) or AMD Ryzen 5 2400 G (4 core 3.6 GHz)'),
(292,23,'rec',4,'Memory: 8 GB RAM'),
(293,23,'rec',5,'Graphics: NVIDIA GTX 1060 (6 GB) or AMD RX 570 (4 GB)'),
(294,23,'rec',6,'DirectX: Version 11'),
(295,23,'rec',7,'Storage: 70 GB available space'),
(296,23,'rec',8,'Additional Notes: DirectX feature level 11_1 required'),
(297,25,'min',1,'OS: Windows 7/8/10 (64-bit OS required)'),
(298,25,'min',2,'Processor: Intel Core i5-2300 2.8 GHz/AMD Phenom II X4 945 3.0 GHz or equivalent'),
(299,25,'min',3,'Memory: 8 GB RAM'),
(300,25,'min',4,'Graphics: NVIDIA GTX 550 Ti 2GB/AMD Radeon HD 7870 2GB or equivalent'),
(301,25,'min',5,'Storage: 30 GB available space'),
(302,25,'rec',1,'OS: Windows 7/8/10 (64-bit OS required)'),
(303,25,'rec',2,'Processor: Intel Core i7 4790 3.6 GHz/AMD FX-9590 4.7 GHz or equivalent'),
(304,25,'rec',3,'Memory: 8 GB RAM'),
(305,25,'rec',4,'Graphics: NVIDIA GTX 780 3GB/AMD Radeon R9 290X 4GB or equivalent'),
(306,25,'rec',5,'Storage: 30 GB available space'),
(307,26,'min',1,'OS *: Windows 7(SP1+) and above'),
(308,26,'min',2,'Processor: x64 or x86'),
(309,26,'min',3,'Memory: 4 GB RAM'),
(310,26,'min',4,'DirectX: Version 10'),
(311,26,'min',5,'Storage: 600 MB available space'),
(312,27,'min',1,'OS:Windows 7'),
(313,27,'min',2,'Processor:2 GHz Intel Dual Core Processor'),
(314,27,'min',3,'Memory:4 GB RAM'),
(315,27,'min',4,'Graphics:Nvidia &amp; AMD (512MB VRAM)'),
(316,27,'min',5,'DirectX®:9.0c'),
(317,27,'min',6,'Hard Drive:31 GB HD space'),
(318,27,'min',7,'Sound:DirectX 9.0c compatible'),
(319,27,'rec',1,'OS:Windows 10'),
(320,27,'rec',2,'Processor:2.3 GHz Intel Quad Core Processor'),
(321,27,'rec',3,'Memory:8 GB RAM'),
(322,27,'rec',4,'Graphics:Nvidia &amp; AMD (1GB VRAM)'),
(323,27,'rec',5,'DirectX®:9.0c'),
(324,27,'rec',6,'Hard Drive:45 GB HD space'),
(325,27,'rec',7,'Sound:DirectX 9.0c compatible'),
(326,28,'min',1,'OS: Windows7,Windows8,Windows10'),
(327,28,'min',2,'Processor: Intel cpu i3'),
(328,28,'min',3,'Memory: 4 GB RAM'),
(329,28,'min',4,'Graphics: GTX 650'),
(330,28,'min',5,'Storage: 2 GB available space'),
(331,28,'min',6,'Sound Card: Realtek'),
(332,28,'rec',1,'OS: Windows7,Windows8,Windows10'),
(333,28,'rec',2,'Processor: Intel cpu i5'),
(334,28,'rec',3,'Memory: 8 GB RAM'),
(335,28,'rec',4,'Graphics: GTX 770'),
(336,28,'rec',5,'Storage: 4 GB available space'),
(337,28,'rec',6,'Sound Card: Realtek'),
(338,29,'min',1,'OS: Windows® 7 (32/64-bit)/Vista/XP'),
(339,29,'min',2,'Processor: 1.7 GHz Processor or better'),
(340,29,'min',3,'Memory: 512 MB RAM'),
(341,29,'min',4,'DirectX: Version 8.1'),
(342,29,'min',5,'Network: Broadband Internet connection'),
(343,29,'min',6,'Storage: 15 GB available space'),
(344,29,'rec',1,'OS: Windows® 7 (32/64-bit)'),
(345,29,'rec',2,'Processor: Pentium 4 processor (3.0GHz, or better)'),
(346,29,'rec',3,'Memory: 1 GB RAM'),
(347,29,'rec',4,'DirectX: Version 9.0c'),
(348,29,'rec',5,'Network: Broadband Internet connection'),
(349,29,'rec',6,'Storage: 15 GB available space'),
(350,30,'min',1,'XP / Vista / 7 / 8 / 10, Processor: 1.6 Ghz, Memory: 2 GB, Hard Disk Space: 1 GB,  Video Card: 128mb Video Memory, capable of Shader Model 1.1, DirectX®: 9.0c or Greater,Mouse, Keyboard.'),
(351,30,'rec',1,'7 / 8 / 10Processor: Dual Core 3.0 Ghz Memory: 4GBHard Disk Space: 1 GB  Video Card: 256mb Video Memory, capable of Shader Model 2.0+DirectX®: 9.0c or Greater'),
(352,31,'min',1,'OS: Windows Vista - Service Pack 1 / Windows XP - Service Pack 3'),
(353,31,'min',2,'Processor: Intel Core 2 Duo 1.8GHz, AMD Athlon X2 64 2.4GHz'),
(354,31,'min',3,'Memory: 1.5GB XP / 1.5GB Vista'),
(355,31,'min',4,'Graphics: 256MB Nvidia 7900 / 256MB ATI X1900'),
(356,31,'min',5,'DirectX Version: DirectX 9.0c Compliant Card'),
(357,31,'min',6,'Hard Drive: 16GB of Hard Disc Space'),
(358,31,'min',7,'Sound Card: 5.1 Channel Audio Card'),
(359,31,'min',8,'Other Requirements: Initial activation requires internet connection; Online play requires log-in to Games For Windows - Live and Rockstar Games Social Club (13+ to register); software instal'),
(360,32,'min',1,'OS: Windows 7 or newer'),
(361,32,'min',2,'Processor: Dual core from Intel or AMD at 2.8 GHz'),
(362,32,'min',3,'Memory: 4 GB RAM'),
(363,32,'min',4,'Graphics: nVidia GeForce 8600/9600GT, ATI/AMD Radeon HD2600/3600'),
(364,32,'min',5,'DirectX: Version 9.0c'),
(365,32,'min',6,'Network: Broadband Internet connection'),
(366,32,'min',7,'Storage: 15 GB available space'),
(367,32,'min',8,'Sound Card: DirectX Compatible');
/*!40000 ALTER TABLE `game_requirements` ENABLE KEYS */;
UNLOCK TABLES;
DROP TABLE IF EXISTS `game_screenshots`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `game_screenshots` (
  `id` int(10) unsigned NOT NULL AUTO_INCREMENT,
  `game_id` int(10) unsigned NOT NULL,
  `position` tinyint(3) unsigned NOT NULL DEFAULT 1,
  `image_url` varchar(500) NOT NULL,
  PRIMARY KEY (`id`),
  KEY `idx_screenshots_game` (`game_id`,`position`),
  CONSTRAINT `fk_screenshots_game` FOREIGN KEY (`game_id`) REFERENCES `games` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=193 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

LOCK TABLES `game_screenshots` WRITE;
/*!40000 ALTER TABLE `game_screenshots` DISABLE KEYS */;
INSERT INTO `game_screenshots` VALUES
(1,1,1,'https://media.rawg.io/media/screenshots/36f/36f941f72e2b2a41629f5fb3bd448688.jpg'),
(2,1,2,'https://media.rawg.io/media/screenshots/290/29096848622521df7555850000236cb6.jpg'),
(3,1,3,'https://media.rawg.io/media/screenshots/807/807685454ea8fb87363eedd49677f49b.jpg'),
(4,1,4,'https://media.rawg.io/media/screenshots/2ee/2eea4d4cce2836f689d9d39d2a4a94d5.jpg'),
(5,1,5,'https://media.rawg.io/media/screenshots/de9/de9b28bdd0bdb9937c7f82e55f845bb6.jpg'),
(6,1,6,'https://media.rawg.io/media/screenshots/3a2/3a2e5f31e2061bc566bcfd30fda56a17.jpg'),
(7,2,1,'https://media.rawg.io/media/screenshots/59e/59e9ba1215b11e43ad64f363bfb7f65b.jpg'),
(8,2,2,'https://media.rawg.io/media/screenshots/e93/e93aa58a1bf6f628507121a206ef856d.jpg'),
(9,2,3,'https://media.rawg.io/media/screenshots/f2a/f2ad5b935bec0757defcbd1245182971.jpg'),
(10,2,4,'https://media.rawg.io/media/screenshots/12d/12d0e3888fde20cb974e2951fad3d4f6.jpg'),
(11,2,5,'https://media.rawg.io/media/screenshots/971/971f056ee50927f331f880271b0ab414.jpg'),
(12,2,6,'https://media.rawg.io/media/screenshots/565/565801fac627e1d6828fe56ea172d5ff.jpg'),
(13,3,1,'https://media.rawg.io/media/screenshots/a17/a175cd14a3a71d740096011cde53da25.jpg'),
(14,3,2,'https://media.rawg.io/media/screenshots/a5b/a5be0295a7bc5fa19b3efe933b1e0bc8.jpg'),
(15,3,3,'https://media.rawg.io/media/screenshots/b0e/b0ec15231bc3271126a7d66b9f0f1416.jpg'),
(16,3,4,'https://media.rawg.io/media/screenshots/6aa/6aac663977e5f90770e6c3aef5056fc0.jpg'),
(17,3,5,'https://media.rawg.io/media/screenshots/e7e/e7ea362a47099a8021c0970ae3004a29.jpg'),
(18,3,6,'https://media.rawg.io/media/screenshots/e34/e34d7a5cdb8161cd8def5e050cb48502.jpg'),
(19,4,1,'https://media.rawg.io/media/screenshots/814/814c25d6fd1fd34a4e6dade645a3bda7.jpg'),
(20,4,2,'https://media.rawg.io/media/screenshots/2ab/2ab0b67e68b6ede6b19d80094b6f7f2a_qTSfS2g.jpg'),
(21,4,3,'https://media.rawg.io/media/screenshots/cd2/cd22af9d6ac593440defac6082760e4a.jpg'),
(22,4,4,'https://media.rawg.io/media/screenshots/9b5/9b51535beb9d9e416cb9aac874091334.jpg'),
(23,4,5,'https://media.rawg.io/media/screenshots/d84/d84d3a16c1e2cb24dcf73e0108d78455.jpg'),
(24,4,6,'https://media.rawg.io/media/screenshots/a55/a5583c11e4fd11a9eb5d52e8ddd41ac3.jpg'),
(25,5,1,'https://media.rawg.io/media/screenshots/a67/a676cdec0eadc42a133ac49e7f2e1aac.jpg'),
(26,5,2,'https://media.rawg.io/media/screenshots/705/705846f6583a6da009a0ae7fcdece36d.jpg'),
(27,5,3,'https://media.rawg.io/media/screenshots/d29/d29b1d2726d69432d2b4180a79b9ee9d.jpg'),
(28,5,4,'https://media.rawg.io/media/screenshots/ed1/ed19ec8ce43f9dd3553df4a6d9301f61.jpg'),
(29,5,5,'https://media.rawg.io/media/screenshots/6c8/6c8983d658a4a24dc8eb9d2f88f1dabf.jpg'),
(30,5,6,'https://media.rawg.io/media/screenshots/92c/92cbe16a795afbc9d9837ed9eae4f22b.jpg'),
(31,6,1,'https://media.rawg.io/media/screenshots/f7d/f7d990724dd553484e527b4096025a65.jpg'),
(32,6,2,'https://media.rawg.io/media/screenshots/0ad/0adfb93f5621bd549b8813b6b4c6e623.jpg'),
(33,6,3,'https://media.rawg.io/media/screenshots/f74/f7431a20a8bb390b813ea751d758ed07.jpg'),
(34,6,4,'https://media.rawg.io/media/screenshots/7bc/7bc2c5288b78693eb9eaa0a06a8361e9.jpg'),
(35,6,5,'https://media.rawg.io/media/screenshots/85f/85fee5a7b12edcbe8352b2d1676296ac.jpg'),
(36,6,6,'https://media.rawg.io/media/screenshots/eb6/eb61692a22bef1e16d43ee1c49f31814.jpg'),
(37,7,1,'https://media.rawg.io/media/screenshots/d7c/d7c05cdfb30ec07147bcd0d3985ec54c.jpg'),
(38,7,2,'https://media.rawg.io/media/screenshots/479/479cb74c874748ca70a3a14e79a0c232.jpg'),
(39,7,3,'https://media.rawg.io/media/screenshots/070/0703edc6d3db345a3acf19b4e6e43ebd.jpg'),
(40,7,4,'https://media.rawg.io/media/screenshots/e4f/e4feaf5b078949102e72780091eb12af.jpg'),
(41,7,5,'https://media.rawg.io/media/screenshots/028/02863a140eea53c1f51fd790aca753aa.jpg'),
(42,7,6,'https://media.rawg.io/media/screenshots/8d2/8d2c0bb90867031f9265ef62c01445c5.jpg'),
(43,8,1,'https://media.rawg.io/media/screenshots/198/198257c08163153e72a31bd61a6cd70b.jpg'),
(44,8,2,'https://media.rawg.io/media/screenshots/9b3/9b3add83516f3737b8054c7469be282a.jpg'),
(45,8,3,'https://media.rawg.io/media/screenshots/64d/64d71a80b0033e091b35c3948046605b.jpg'),
(46,8,4,'https://media.rawg.io/media/screenshots/8d7/8d77b08c45b3232961b443677fa06a5f.jpg'),
(47,8,5,'https://media.rawg.io/media/screenshots/a96/a96e960d87fc209488ef25da79b92a84.jpg'),
(48,8,6,'https://media.rawg.io/media/screenshots/8ed/8edc8d65ba1c1ab001a3fb1bd6fdeeb6.jpg'),
(49,9,1,'https://media.rawg.io/media/screenshots/f95/f9518b1d99210c0cae21fc09e95b4e31.jpg'),
(50,9,2,'https://media.rawg.io/media/screenshots/a5c/a5c95ea539c87d5f538763e16e18fb99.jpg'),
(51,9,3,'https://media.rawg.io/media/screenshots/a7e/a7e990bc574f4d34e03b5926361d1ee7.jpg'),
(52,9,4,'https://media.rawg.io/media/screenshots/eb0/eb0a2c0de9194a635fc0cd04f5a29ae7.jpg'),
(53,9,5,'https://media.rawg.io/media/screenshots/ec7/ec7f05fb82290fea9647b7879fe9a6bf.jpg'),
(54,9,6,'https://media.rawg.io/media/screenshots/260/260559fbefce0b36c66ae5e280c7d774.jpg'),
(55,10,1,'https://media.rawg.io/media/screenshots/1ac/1ac19f31974314855ad7be266adeb500.jpg'),
(56,10,2,'https://media.rawg.io/media/screenshots/6a0/6a08afca95261a2fe221ea9e01d28762.jpg'),
(57,10,3,'https://media.rawg.io/media/screenshots/cdd/cdd31b6b4a687425a87b5ce231ac89d7.jpg'),
(58,10,4,'https://media.rawg.io/media/screenshots/862/862397b153221a625922d3bb66337834.jpg'),
(59,10,5,'https://media.rawg.io/media/screenshots/166/166787c442a45f52f4f230c33fd7d605.jpg'),
(60,10,6,'https://media.rawg.io/media/screenshots/f63/f6373ee614046d81503d63f167181803.jpg'),
(61,11,1,'https://media.rawg.io/media/screenshots/221/221a03c11e5ff9f765d62f60d4b4cbf5.jpg'),
(62,11,2,'https://media.rawg.io/media/screenshots/173/1737ff43c14f40294011a209b1012875.jpg'),
(63,11,3,'https://media.rawg.io/media/screenshots/b11/b11a2ae0664f0e8a1ef2346f99df26e1.jpg'),
(64,11,4,'https://media.rawg.io/media/screenshots/9b1/9b107a790909b31918ebe2f40547cc85.jpg'),
(65,11,5,'https://media.rawg.io/media/screenshots/d05/d058fc7f7fa6128916c311eb14267fed.jpg'),
(66,11,6,'https://media.rawg.io/media/screenshots/415/41543dcc12dffc8e97d85a56ad42cda8.jpg'),
(67,12,1,'https://media.rawg.io/media/screenshots/ff1/ff16661bb15f7969b44f6c4118870e44.jpg'),
(68,12,2,'https://media.rawg.io/media/screenshots/41b/41bb769d247412eac3336dec934aed72.jpg'),
(69,12,3,'https://media.rawg.io/media/screenshots/754/754545acdbf71f56e8902a07c7d20696.jpg'),
(70,12,4,'https://media.rawg.io/media/screenshots/fd8/fd873cab4c66db0b8e85d8a66e940074.jpg'),
(71,12,5,'https://media.rawg.io/media/screenshots/7db/7db2954f7908b6749c36a5f3c9052f65.jpg'),
(72,12,6,'https://media.rawg.io/media/screenshots/337/337a3e98b5933f456a2b37b59fab5f39.jpg'),
(73,13,1,'https://media.rawg.io/media/screenshots/99e/99e94bd55eb75fa6e75c3dcbb1a570b2.jpg'),
(74,13,2,'https://media.rawg.io/media/screenshots/2f0/2f0297a46934d9fa914c626902b1ce20.jpg'),
(75,13,3,'https://media.rawg.io/media/screenshots/3b3/3b3713fbca6194dfc4d6e8a8d006d354.jpg'),
(76,13,4,'https://media.rawg.io/media/screenshots/c6f/c6f9afc3e4dd51068b22f04acbc6ca99.jpg'),
(77,13,5,'https://media.rawg.io/media/screenshots/748/74841207eec76ebc7fc03210168bfb7e.jpg'),
(78,13,6,'https://media.rawg.io/media/screenshots/e72/e7256b4caedf099bcb8ebd332f892334.jpg'),
(79,14,1,'https://media.rawg.io/media/screenshots/4f9/4f9d5efdecfb63cb99f1baa4c0ceb3bf.jpg'),
(80,14,2,'https://media.rawg.io/media/screenshots/80f/80f373082b2a74da3f9c3fe2b877dcd0.jpg'),
(81,14,3,'https://media.rawg.io/media/screenshots/a87/a8733e877f8fbe45e4a727c22a06aa2e.jpg'),
(82,14,4,'https://media.rawg.io/media/screenshots/3f9/3f91678c6805a76419fa4ea3a045a909.jpg'),
(83,14,5,'https://media.rawg.io/media/screenshots/417/4170bf07be43a8d8249193883f87f1c1.jpg'),
(84,14,6,'https://media.rawg.io/media/screenshots/2a4/2a4250f83ad9e959d8b4ca9376ae34ea.jpg'),
(85,15,1,'https://media.rawg.io/media/screenshots/4c0/4c043fd1a5ff78900483f2e82580fea0.jpg'),
(86,15,2,'https://media.rawg.io/media/screenshots/c90/c9071628c238fbc20b366e2413dd8b4a.jpg'),
(87,15,3,'https://media.rawg.io/media/screenshots/e29/e293b0f98092b8c0dbe24d66846088bb.jpg'),
(88,15,4,'https://media.rawg.io/media/screenshots/168/16867bc76b385eb0fb749e41f7ada93d.jpg'),
(89,15,5,'https://media.rawg.io/media/screenshots/fb9/fb917e562f311f48ff8d27632bd29a80.jpg'),
(90,15,6,'https://media.rawg.io/media/screenshots/5f2/5f2ca569912add2a211b20ba3f576b97.jpg'),
(91,16,1,'https://media.rawg.io/media/screenshots/7b8/7b8895a23e8ca0dbd9e1ba24696579d9.jpg'),
(92,16,2,'https://media.rawg.io/media/screenshots/b8c/b8cee381079d58b981594ede46a3d6ca.jpg'),
(93,16,3,'https://media.rawg.io/media/screenshots/fd6/fd6e41d4c30c098158568aef32dfed35.jpg'),
(94,16,4,'https://media.rawg.io/media/screenshots/2ed/2ed3b2791b3bbed6b98bf362694aeb73.jpg'),
(95,16,5,'https://media.rawg.io/media/screenshots/857/8573b9f4f06a0c112d6e39cdf3544881.jpg'),
(96,16,6,'https://media.rawg.io/media/screenshots/985/985e3e1f1d1af1ab0797d43a95d472cc.jpg'),
(97,17,1,'https://media.rawg.io/media/screenshots/3bd/3bd2710bd1ffb6664fdea7b83afd067e.jpg'),
(98,17,2,'https://media.rawg.io/media/screenshots/d4e/d4e9b13f54748584ccbd6f998094dade.jpg'),
(99,17,3,'https://media.rawg.io/media/screenshots/599/59946a630e9c7871003763d63184404a.jpg'),
(100,17,4,'https://media.rawg.io/media/screenshots/c5d/c5dad426038d7d12f933eedbeab48ff3.jpg'),
(101,17,5,'https://media.rawg.io/media/screenshots/b32/b326fa01c82db82edd41ed299886ee44.jpg'),
(102,17,6,'https://media.rawg.io/media/screenshots/091/091e95b49d5a22de036698fc731395a2.jpg'),
(103,18,1,'https://media.rawg.io/media/screenshots/8af/8af6188357426890cbc8c8a34d9e7b75.jpg'),
(104,18,2,'https://media.rawg.io/media/screenshots/3b5/3b542c954ba5bd2f32da067c8122cd80.jpg'),
(105,18,3,'https://media.rawg.io/media/screenshots/3d6/3d6066e45d259d2e83bf6767e6113d94.jpg'),
(106,18,4,'https://media.rawg.io/media/screenshots/e49/e49327df2404df6c5dafa8eac7990852.jpg'),
(107,18,5,'https://media.rawg.io/media/screenshots/5dd/5dd3e53131bbfe6278bd15b9abe261a0.jpg'),
(108,18,6,'https://media.rawg.io/media/screenshots/e99/e995e154d4f9e2df0367adea528a72c5.jpg'),
(109,19,1,'https://media.rawg.io/media/screenshots/bf0/bf07e2c6d2c888d372917d9ef453c8a4.jpg'),
(110,19,2,'https://media.rawg.io/media/screenshots/9d3/9d38833952812ad7888a6dc21699934f.jpg'),
(111,19,3,'https://media.rawg.io/media/screenshots/595/59572d257b6797986e4eabcd1ee023fd.jpg'),
(112,19,4,'https://media.rawg.io/media/screenshots/f71/f71c23eb76f050d6180490e82d58d799.jpg'),
(113,19,5,'https://media.rawg.io/media/screenshots/871/8713411d5332ceb2b4092073a6f5f3f2.jpg'),
(114,19,6,'https://media.rawg.io/media/screenshots/985/985b56daa78e0a23133518d4226e9f97.jpg'),
(115,20,1,'https://media.rawg.io/media/screenshots/adb/adbbb37113618ee107459cd5c344f2a8.jpg'),
(116,20,2,'https://media.rawg.io/media/screenshots/616/61643dd96e936d29eb68cf53b2334e53.jpg'),
(117,20,3,'https://media.rawg.io/media/screenshots/864/8644946ba14a03ab69f0766c42a03f80.jpg'),
(118,20,4,'https://media.rawg.io/media/screenshots/f87/f87ad2b8f02b56e36c57b25cf8eac042.jpg'),
(119,20,5,'https://media.rawg.io/media/screenshots/194/194e0962afa272604300001718a07793.jpg'),
(120,20,6,'https://media.rawg.io/media/screenshots/297/29716964351ecd82545f1de3a50dfc4e.jpg'),
(121,21,1,'https://media.rawg.io/media/screenshots/edf/edfcbdf85f02f871263dabf1b4f0aa87.jpg'),
(122,21,2,'https://media.rawg.io/media/screenshots/4c6/4c6da2f36396d4ed51f82ba6159fa39b.jpg'),
(123,21,3,'https://media.rawg.io/media/screenshots/6aa/6aa56ef1485c8b287a913fa842883daa.jpg'),
(124,21,4,'https://media.rawg.io/media/screenshots/cb1/cb148b52fe857f5b0b83ae9c01f56d8e.jpg'),
(125,21,5,'https://media.rawg.io/media/screenshots/aea/aea38b33b90054f8fe4cc8bb05253b1d.jpg'),
(126,21,6,'https://media.rawg.io/media/screenshots/c1d/c1d6333b2da0f920e8de10c14d3c6093.jpg'),
(127,22,1,'https://media.rawg.io/media/screenshots/01f/01f62d7064838a5c3202acfc61503487.jpg'),
(128,22,2,'https://media.rawg.io/media/screenshots/7f5/7f517e07e36e4af5a7c0b86a7d42853f.jpg'),
(129,22,3,'https://media.rawg.io/media/screenshots/aca/aca089b963a42ec4cbf56b5e5334af8e.jpg'),
(130,22,4,'https://media.rawg.io/media/screenshots/3aa/3aa6f71eba1d64e671bd45826ca96560.jpg'),
(131,22,5,'https://media.rawg.io/media/screenshots/d8e/d8ed29c7c0b41e4013588847944ed446.jpg'),
(132,22,6,'https://media.rawg.io/media/screenshots/146/146e418797aca19296f90d259207414c.jpg'),
(133,23,1,'https://media.rawg.io/media/screenshots/d68/d6868e5f7bce66e326bd48b11ba24b13.jpeg'),
(134,23,2,'https://media.rawg.io/media/screenshots/928/928cdaf4ae204f202d177bbd65e911b3.jpeg'),
(135,23,3,'https://media.rawg.io/media/screenshots/a54/a549a06ebe89c570cabb57308c4c42a5.jpeg'),
(136,23,4,'https://media.rawg.io/media/screenshots/f02/f0279f8199da3e91134078e737e5fbcf.jpg'),
(137,23,5,'https://media.rawg.io/media/screenshots/e87/e87c57660c7c37fe973c6dd6ebcc1ac6.jpeg'),
(138,23,6,'https://media.rawg.io/media/screenshots/5b7/5b7280fe437c39d3ce501a867c46a998.jpeg'),
(139,24,1,'https://media.rawg.io/media/screenshots/818/818cc34134cb22fb18fda8edec7144a3.jpg'),
(140,24,2,'https://media.rawg.io/media/screenshots/003/003a559bc0b47a4e5f2928f18a8d9142.jpg'),
(141,24,3,'https://media.rawg.io/media/screenshots/75d/75d8fbb3254f5b06f1a3f9a026d9c122.jpg'),
(142,24,4,'https://media.rawg.io/media/screenshots/ca3/ca3bdc1a51fc90a96c860ab6db8a313c.jpg'),
(143,24,5,'https://media.rawg.io/media/screenshots/575/5751a70c954618a99ec574f32be7ad43.jpg'),
(144,24,6,'https://media.rawg.io/media/screenshots/2e7/2e7304d3b9e670f943d0bd1e4be090f0.jpg'),
(145,25,1,'https://media.rawg.io/media/screenshots/f55/f5598897e0e418c67521f2213dceb459.jpg'),
(146,25,2,'https://media.rawg.io/media/screenshots/37c/37ce90b25d84e531743917165115d24c.jpg'),
(147,25,3,'https://media.rawg.io/media/screenshots/fd3/fd3a97519e6d1b73f429f6bfcfb3bcf5.jpg'),
(148,25,4,'https://media.rawg.io/media/screenshots/069/0691b4c1b839e55531d8c3206cd83dd7.jpg'),
(149,25,5,'https://media.rawg.io/media/screenshots/cc0/cc0b3e29b579faae8d8585fd9ecff142.jpg'),
(150,25,6,'https://media.rawg.io/media/screenshots/99c/99c81029aeace339293753186246099f.jpg'),
(151,26,1,'https://media.rawg.io/media/screenshots/512/512f4bc2092016478ddcb9e7e60aeec0.jpg'),
(152,26,2,'https://media.rawg.io/media/screenshots/63d/63d30699e8fcab9c808e6714d9d3fd59.jpg'),
(153,26,3,'https://media.rawg.io/media/screenshots/de0/de04bbc0fd9904071ef25bf23113c8c4.jpg'),
(154,26,4,'https://media.rawg.io/media/screenshots/eed/eedbbca4ae2debf2d4e23e55d1f6cff7.jpg'),
(155,26,5,'https://media.rawg.io/media/screenshots/59f/59f472b3ed7b414777a29213d70b4d17.jpg'),
(156,26,6,'https://media.rawg.io/media/screenshots/e58/e58d31146e4a9e3786dabcbfc30126bc.jpg'),
(157,27,1,'https://media.rawg.io/media/screenshots/c38/c38f5aa479eebab20cedcdae370e6e18.jpg'),
(158,27,2,'https://media.rawg.io/media/screenshots/442/442be5656b314e3289ecd1486b5282f1.jpg'),
(159,27,3,'https://media.rawg.io/media/screenshots/c2c/c2ccfeaeda357f932d1899a91f298850.jpg'),
(160,27,4,'https://media.rawg.io/media/screenshots/a18/a18da938def6ce6e5b571f1c20272ab0.jpg'),
(161,27,5,'https://media.rawg.io/media/screenshots/a5d/a5da0d01195f01cdedec974d52892128.jpg'),
(162,27,6,'https://media.rawg.io/media/screenshots/4ee/4ee5c3c8b850ab4ba8e04b9f5d5ab060.jpg'),
(163,28,1,'https://media.rawg.io/media/screenshots/353/353c1e834e7da7d6ceaa6beaff529c29.jpg'),
(164,28,2,'https://media.rawg.io/media/screenshots/e50/e50f822107b8cc6af57aa21d76524149.jpg'),
(165,28,3,'https://media.rawg.io/media/screenshots/ae9/ae9e9f7bfe19c63bd16151f81f81a7ed.jpg'),
(166,28,4,'https://media.rawg.io/media/screenshots/14e/14e33eccb109558b0524761340ff2023.jpg'),
(167,28,5,'https://media.rawg.io/media/screenshots/45d/45d16955ac9e90141b726684a07db02a.jpg'),
(168,28,6,'https://media.rawg.io/media/screenshots/b77/b77629938389a41160d3b2a56eaed568.jpg'),
(169,29,1,'https://media.rawg.io/media/screenshots/596/5968ba06bac8bee0ec7e9d03c970c421.jpg'),
(170,29,2,'https://media.rawg.io/media/screenshots/94f/94f4eb0b3d1fde7a37ec84f0f66f7f87.jpg'),
(171,29,3,'https://media.rawg.io/media/screenshots/a0a/a0ad82cad18d0a2466d1d5f12bf8858c.jpg'),
(172,29,4,'https://media.rawg.io/media/screenshots/a83/a83038d2ec296522ab1b9ab0521b1ec3.jpg'),
(173,29,5,'https://media.rawg.io/media/screenshots/8d4/8d488a3e65256ec777c8097b0faacc78.jpg'),
(174,29,6,'https://media.rawg.io/media/screenshots/707/707c7488bd6e35bc74d274a923bc1df2.jpg'),
(175,30,1,'https://media.rawg.io/media/screenshots/3af/3afd69426804e7162edbe03cd9f8d0f4.jpg'),
(176,30,2,'https://media.rawg.io/media/screenshots/48c/48c7e3e1268467b91b24c7da7c6539df.jpg'),
(177,30,3,'https://media.rawg.io/media/screenshots/84b/84b447d4df99d42ffe479c7feb438171.jpg'),
(178,30,4,'https://media.rawg.io/media/screenshots/de0/de053efd6104719567d23fb0dad58b92.jpg'),
(179,30,5,'https://media.rawg.io/media/screenshots/490/4907be07a7771c8a7f0eb30c3a1fadc0.jpg'),
(180,30,6,'https://media.rawg.io/media/screenshots/485/485ce1d6c733357664be153777097af1.jpg'),
(181,31,1,'https://media.rawg.io/media/screenshots/07f/07f7cf80741ff306e4eca982c3e64ac8.jpg'),
(182,31,2,'https://media.rawg.io/media/screenshots/fef/fefd51ec13aa33acbd796ef79bcef7cb.jpg'),
(183,31,3,'https://media.rawg.io/media/screenshots/b78/b78ffd258d5793be704c380e572748bc.jpg'),
(184,31,4,'https://media.rawg.io/media/screenshots/17c/17c85ab9dfc4fda8e1e5ba72932ef2bf.jpg'),
(185,31,5,'https://media.rawg.io/media/screenshots/a12/a12ca99cc74c1e7eba7100b0891dd1e0.jpg'),
(186,31,6,'https://media.rawg.io/media/screenshots/b25/b254f9729ae3f36a9ccffccaa01d5cf6.jpg'),
(187,32,1,'https://media.rawg.io/media/screenshots/cef/cefd0f45c88be2d6e2ff7eed94c16cf3.jpg'),
(188,32,2,'https://media.rawg.io/media/screenshots/e2a/e2a1a6c8b07bcdb91d7c6050b16854c5.jpg'),
(189,32,3,'https://media.rawg.io/media/screenshots/55e/55e2c2ff16229eef87cfd8728ca537ac.jpg'),
(190,32,4,'https://media.rawg.io/media/screenshots/601/601ceb08d04da42f4de5d8b9016f31a6.jpg'),
(191,32,5,'https://media.rawg.io/media/screenshots/f02/f02a389dafd748b801cb4ff971a868af.jpg'),
(192,32,6,'https://media.rawg.io/media/screenshots/da6/da6e4cba4e5787674d0e6877d1fc426a.jpg');
/*!40000 ALTER TABLE `game_screenshots` ENABLE KEYS */;
UNLOCK TABLES;
DROP TABLE IF EXISTS `game_tags`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `game_tags` (
  `game_id` int(10) unsigned NOT NULL,
  `tag` enum('new','sale','top','hit') NOT NULL,
  PRIMARY KEY (`game_id`,`tag`),
  CONSTRAINT `fk_tags_game` FOREIGN KEY (`game_id`) REFERENCES `games` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

LOCK TABLES `game_tags` WRITE;
/*!40000 ALTER TABLE `game_tags` DISABLE KEYS */;
INSERT INTO `game_tags` VALUES
(1,'new'),
(1,'sale'),
(1,'top'),
(1,'hit'),
(2,'new'),
(2,'hit'),
(3,'new'),
(3,'sale'),
(4,'sale'),
(5,'new'),
(5,'top'),
(5,'hit'),
(6,'new'),
(6,'sale'),
(6,'top'),
(7,'top'),
(7,'hit'),
(8,'sale'),
(8,'top'),
(8,'hit'),
(9,'top'),
(9,'hit'),
(10,'top'),
(10,'hit'),
(11,'top'),
(11,'hit'),
(13,'top'),
(13,'hit'),
(14,'top'),
(15,'top'),
(16,'top'),
(16,'hit'),
(17,'top'),
(17,'hit'),
(18,'top'),
(18,'hit'),
(19,'top'),
(19,'hit'),
(20,'top'),
(22,'top'),
(22,'hit'),
(23,'top'),
(23,'hit'),
(26,'top'),
(28,'top'),
(28,'hit'),
(29,'top'),
(31,'top'),
(32,'top');
/*!40000 ALTER TABLE `game_tags` ENABLE KEYS */;
UNLOCK TABLES;
DROP TABLE IF EXISTS `games`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `games` (
  `id` int(10) unsigned NOT NULL AUTO_INCREMENT,
  `slug` varchar(120) NOT NULL,
  `title` varchar(160) NOT NULL,
  `genre_id` tinyint(3) unsigned NOT NULL,
  `platform_id` tinyint(3) unsigned NOT NULL,
  `price` decimal(10,2) NOT NULL,
  `old_price` decimal(10,2) DEFAULT NULL,
  `rating` decimal(3,2) NOT NULL DEFAULT 0.00,
  `reviews_count` int(10) unsigned NOT NULL DEFAULT 0,
  `cover` tinyint(3) unsigned NOT NULL DEFAULT 1,
  `popularity` tinyint(3) unsigned NOT NULL DEFAULT 0,
  `release_date` date DEFAULT NULL,
  `description` text DEFAULT NULL,
  `platform_detail` varchar(190) DEFAULT NULL,
  `developer` varchar(120) DEFAULT NULL,
  `age_rating` varchar(8) DEFAULT NULL,
  `language` varchar(60) DEFAULT NULL,
  `rawg_id` int(10) unsigned DEFAULT NULL,
  `rawg_slug` varchar(160) DEFAULT NULL,
  `rawg_url` varchar(255) DEFAULT NULL,
  `metacritic` tinyint(3) unsigned DEFAULT NULL,
  `background_image` varchar(500) DEFAULT NULL,
  `rawg_added` int(10) unsigned NOT NULL DEFAULT 0,
  `rawg_updated_at` datetime DEFAULT NULL,
  `created_at` datetime NOT NULL DEFAULT current_timestamp(),
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_games_slug` (`slug`),
  UNIQUE KEY `uq_games_rawg_id` (`rawg_id`),
  KEY `idx_games_genre` (`genre_id`),
  KEY `idx_games_platform` (`platform_id`),
  CONSTRAINT `fk_games_genre` FOREIGN KEY (`genre_id`) REFERENCES `genres` (`id`),
  CONSTRAINT `fk_games_platform` FOREIGN KEY (`platform_id`) REFERENCES `platforms` (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=33 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

LOCK TABLES `games` WRITE;
/*!40000 ALTER TABLE `games` DISABLE KEYS */;
INSERT INTO `games` VALUES
(1,'elden-ring','Elden Ring',1,1,1299.00,1620.00,4.38,1508,5,98,'2022-02-25','The Golden Order has been broken.\n\nRise, Tarnished, and be guided by grace to brandish the power of the Elden Ring and become an Elden Lord in the Lands Between.\n\nIn the Lands Between ruled by Queen Marika the Eternal, the Elden Ring, the source of the Erdtree, has been shattered.\n\nMarika\'s offspring, demigods all, claimed the shards of the Elden Ring known as the Great Runes, and the mad taint of their newfound strength triggered a war: The Shattering. A war that meant abandonment by the Greater Will.\n\nAnd now the guidance of grace will be brought to the Tarnished who were spurned by the grace of gold and exiled from the Lands Between. Ye dead who yet live, your grace long lost, follow the path to the Lands Between beyond the foggy sea to stand before the Elden Ring.','PC, Xbox One, PlayStation 4, Xbox Series S/X, PlayStation 5','FromSoftware','18+',NULL,326243,'elden-ring','https://rawg.io/games/elden-ring',95,'https://media.rawg.io/media/games/b29/b294fdd866dcdb643e7bab370a552855.jpg',8243,'2026-12-10 11:51:10','2026-12-10 11:51:07'),
(2,'hades-2','Hades II',1,1,649.00,NULL,4.36,148,2,92,'2025-09-25','The first-ever sequel from Supergiant Games builds on the best aspects of the original god-like rogue-like dungeon crawler in an all-new, action-packed, endlessly replayable experience rooted in the Underworld of Greek myth and its deep connections to the dawn of witchcraft.\nBATTLE BEYOND THE UNDERWORLD\nAs the immortal Princess of the Underworld, you\'ll explore a bigger, deeper mythic world, vanquishing the forces of the Titan of Time with the full might of Olympus behind you, in a sweeping story that continually unfolds through your every setback and accomplishment.\nMASTER WITCHCRAFT AND DARK SORCERY\nInfuse your legendary weapons of Night with ancient magick, so that none may stand in your way. Become stronger still with powerful Boons from more than a dozen Olympian gods, from Apollo to Zeus. There are nearly limitless ways to build your abilities.','Xbox Series S/X, PC, Nintendo Switch','Supergiant Games',NULL,NULL,891238,'hades-ii','https://rawg.io/games/hades-ii',NULL,'https://media.rawg.io/media/games/8fd/8fd2e8317849fd265ad8781c324d4ec2.jpg',901,'2026-12-10 11:51:11','2026-12-10 11:51:07'),
(3,'frostpunk-2','Frostpunk 2',3,1,899.00,1120.00,4.05,81,3,88,'2024-09-20','Discover a city-survival game set 30 years after an apocalyptic blizzard ravaged Earth, transforming our world into a harsh, icy wasteland. In Frostpunk 2, you must face a new deadly threat that appears on the horizon – human nature and its unsatiated thirst for power.','macOS, PC, PlayStation 5, Xbox Series S/X','11 Bit Studios',NULL,NULL,647660,'frostpunk-2','https://rawg.io/games/frostpunk-2',NULL,'https://media.rawg.io/media/games/a73/a732e6a5261699e1ba3a3c1c3926a7b7.jpg',431,'2026-12-10 11:51:12','2026-12-10 11:51:07'),
(4,'cyberpunk-2077','Cyberpunk 2077',1,1,999.00,1250.00,4.24,3068,4,95,'2020-12-10','Cyberpunk 2077 is a science fiction game loosely based on the role-playing game Cyberpunk 2020.\r\n\r\n###Setting\r\nThe game is set in the year 2077 in a fictional futuristic metropolis Night City in California. In the world of the game, there are developed cybernetic augmentations that enhance people\'s strength, agility, and memory. The city is governed by corporations. Many jobs are taken over by the robots, leaving a lot of people poor and homeless. Night City has a roaring underworld, with black markets, underground surgeons, drug dealers, and street gangs abound.\r\n\r\n###Characters\r\nThe main protagonist is fully customizable, including his or her sex and appearance, and goes by the nickname V. He or she is an underground mercenary who does “dirty business” for the various contractors. An NPC companion named Jackie joins the protagonist early at the game, and various other companions may join the player on certain missions as the plot demands. However, the game has no parties and no companion system.\r\n\r\n###Gameplay\r\nThe player controls V from the first person view, with the third-person view used for cutscenes only. The protagonist can travel across the city on feet or using various vehicles, in a manner some observers compared to GTA series. There are many options for the character customization, including three character classes, and a variety of augmentations V can install to enhance his or her abilities.','Nintendo Switch, PlayStation 4, PC, Xbox Series S/X, PlayStation 5, Xbox One','CD PROJEKT RED, CD PROJEKT','18+',NULL,41494,'cyberpunk-2077','https://rawg.io/games/cyberpunk-2077',73,'https://media.rawg.io/media/games/26d/26d4437715bee60138dab4a7c8c59c92.jpg',14099,'2026-12-10 11:51:13','2026-12-10 11:51:07'),
(5,'baldurs-gate-3','Baldur\'s Gate 3',7,1,1299.00,NULL,4.42,1078,1,97,'2023-08-03','Gather your party, and return to the Forgotten Realms in a tale of fellowship and betrayal, sacrifice and survival, and the lure of absolute power.\r\n\r\nMysterious abilities are awakening inside you, drawn from a Mind Flayer parasite planted in your brain. Resist, and turn darkness against itself. Or embrace corruption, and become ultimate evil.\r\n\r\nFrom the creators of Divinity: Original Sin 2 comes a next-generation RPG, set in the world of Dungeons and Dragons.\r\n\r\nChoose from a wide selection of D&D races and classes, or play as an origin character with a hand-crafted background. Adventure, loot, battle and romance as you journey through the Forgotten Realms and beyond. Play alone, and select your companions carefully, or as a party of up to four in multiplayer.\r\n\r\nAbducted, infected, lost. You are turning into a monster, but as the corruption inside you grows, so does your power. That power may help you to survive, but there will be a price to pay, and more than any ability, the bonds of trust that you build within your party could be your greatest strength. Caught in a conflict between devils, deities, and sinister otherworldly forces, you will determine the fate of the Forgotten Realms together.\r\n\r\nForged with the new Divinity 4.0 engine, Baldur’s Gate 3 gives you unprecedented freedom to explore, experiment, and interact with a world that reacts to your choices. A grand, cinematic narrative brings you closer to your characters than ever before, as you venture through our biggest world yet.\r\n\r\nThe Forgotten Realms are a vast, detailed and diverse world, and there are secrets to be discovered all around you -- verticality is a vital part of exploration. Sneak, dip, shove, climb, and jump as you journey from the depths of the Underdark to the glittering rooftops of the Upper City. How you survive, and the mark you leave on the world, is up to you.','macOS, PC, Xbox Series S/X, PlayStation 5','Larian Studios','18+',NULL,324997,'baldurs-gate-3','https://rawg.io/games/baldurs-gate-3',97,'https://media.rawg.io/media/games/699/69907ecf13f172e9e144069769c3be73.jpg',4825,'2026-12-10 11:51:14','2026-12-10 11:51:07'),
(6,'starfield','Starfield',7,1,1199.00,1500.00,3.25,360,6,80,'2023-09-06','Starfield is the first new universe in 25 years from Bethesda Game Studios, the award-winning creators of The Elder Scrolls V: Skyrim and Fallout 4. In this next generation role-playing game set amongst the stars, create any character you want and explore with unparalleled freedom as you embark on an epic journey to answer humanity’s greatest mystery.\n\nThe year is 2330. Humanity has ventured beyond our solar system, settling new planets, and living as a spacefaring people. From humble beginnings as a space miner, you will join Constellation – the last group of space explorers seeking rare artifacts throughout the galaxy – and navigate the vast expanse of the Settled Systems in Bethesda Game Studios’ biggest and most ambitious game.','PC, Xbox Series S/X','Bethesda Game Studios','18+',NULL,58779,'starfield','https://rawg.io/games/starfield',88,'https://media.rawg.io/media/games/ba8/ba82c971336adfd290e4c0eab6504fcf.jpg',1973,'2026-12-10 11:51:16','2026-12-10 11:51:07'),
(7,'dark-souls-3','Dark Souls III',1,1,799.00,NULL,4.40,2811,7,85,'2016-04-11','Dark Souls III is the fourth installment in the Dark Souls series, now introducing the players to the world of Lothric, a kingdom which has suffered the fate similar to its counterparts from the previous games, descending from its height to utter darkness. A new tale of dark fantasy offers to create and guide the path of game’s protagonist, the Ashen One, through the dangers of the world before him.\nSharing many gameplay similarities with previous installments of the Souls series, Dark Souls III improves at what it is best. These features are the unforgiving difficulty and unique, overwhelming environments. Let alone the soundtracks, allowing players to travel through the familiar locations and encounter new obstacles alike, resulting in a great test of nerves, while also giving the fruit of resolving the secrets and echoes of the past of Dark Souls series.\nThe new changes to the systems of multiplayer, crafting and combat will offer new and experienced players to challenge themselves on the field of battle, and to enhance the playthrough with each consecutive New Game +, where the in-game cycle never indeed ends, allowing for a multitude of different playstyles, and showing different events based on player’s actions.','Xbox One, PlayStation 4, PC','BANDAI NAMCO Entertainment America, FromSoftware','18+',NULL,2551,'dark-souls-iii','https://rawg.io/games/dark-souls-iii',89,'https://media.rawg.io/media/games/da1/da1b267764d77221f07a4386b6548e5a.jpg',11306,'2026-12-10 11:51:17','2026-12-10 11:51:07'),
(8,'sekiro','Sekiro',1,1,999.00,1250.00,4.38,2158,8,83,'2019-03-22','Sekiro: Shadows Die Twice is a game about a ninja (or shinobi, as they call it), who is seeking revenge in the Sengoku era Japan.\n\n###Plot\nThe game is set in the 16th century in a fictionalized version of Japan. The main protagonist is a member of a shinobi clan. A samurai from the rival Ashina clan captured the protagonist\'s master, and the protagonist himself lost his arm trying to protect his leader. However, a sculptor of Buddha statues managed to replace the lost limb with an advanced prosthetic arm. The protagonist accepted a new name, Sekiro, meaning “one-armed wolf”. Now his goal is to avenge his clan and to save his leader from the hands of their enemies.\n\n###Gameplay\nThe player controls Sekiro from the third person view and navigates the character as he fights multiple enemies. Sekiro: Shadows Die Twice features an innovative combat system that doesn\'t use hit points. Instead, the opponents can be killed with a single precision strike. However, the player has to fight his or her way through the opponent\'s blocks and parries to land the deadly blow. The main character fights with his sword (katana) in the right hand, while his left hand can host a variety of upgrades, such as an ax, a torch, or a shield. The game also emphasizes stealth action. The player has to use a grappling hook to access multiple locations. Sekiro: Shadows Die Twice has no multiplayer.','Xbox One, PC, PlayStation 4','FromSoftware','18+',NULL,50734,'shadows-die-twice','https://rawg.io/games/shadows-die-twice',90,'https://media.rawg.io/media/games/67f/67f62d1f062a6164f57575e0604ee9f6.jpg',8460,'2026-12-10 11:51:18','2026-12-10 11:51:07'),
(9,'grand-theft-auto-v','Grand Theft Auto V',1,1,899.00,NULL,4.47,7462,1,60,'2013-09-17','Rockstar Games went bigger, since their previous installment of the series. You get the complicated and realistic world-building from Liberty City of GTA4 in the setting of lively and diverse Los Santos, from an old fan favorite GTA San Andreas. 561 different vehicles (including every transport you can operate) and the amount is rising with every update. \nSimultaneous storytelling from three unique perspectives: \nFollow Michael, ex-criminal living his life of leisure away from the past, Franklin, a kid that seeks the better future, and Trevor, the exact past Michael is trying to run away from. \nGTA Online will provide a lot of additional challenge even for the experienced players, coming fresh from the story mode. Now you will have other players around that can help you just as likely as ruin your mission. Every GTA mechanic up to date can be experienced by players through the unique customizable character, and community content paired with the leveling system tends to keep everyone busy and engaged.\n\nEspañol\nRockstar Games se hizo más grande desde su entrega anterior de la serie. Obtienes la construcción del mundo complicada y realista de Liberty City de GTA4 en el escenario de Los Santos, un viejo favorito de los fans, GTA San Andreas. 561 vehículos diferentes (incluidos todos los transportes que puede operar) y la cantidad aumenta con cada actualización.\nNarración simultánea desde tres perspectivas únicas:\nSigue a Michael, ex-criminal que vive su vida de ocio lejos del pasado, Franklin, un niño que busca un futuro mejor, y Trevor, el pasado exacto del que Michael está tratando de huir.\nGTA Online proporcionará muchos desafíos adicionales incluso para los jugadores experimentados, recién llegados del modo historia. Ahora tendrás otros jugadores cerca que pueden ayudarte con la misma probabilidad que arruinar tu misión. Los jugadores pueden experimentar todas las mecánicas de GTA actualizadas a través del personaje personalizable único, y el contenido de la comunidad combinado con el sistema de nivelación tiende a mantener a todos ocupados y comprometidos.','PlayStation 5, Xbox Series S/X, PlayStation 3, PC, PlayStation 4, Xbox 360','Rockstar North, Rockstar Games','18+',NULL,3498,'grand-theft-auto-v','https://rawg.io/games/grand-theft-auto-v',92,'https://media.rawg.io/media/games/20a/20aa03a10cda45239fe22d035c0ebe64.jpg',22787,'2026-12-10 11:51:19','2026-12-10 11:51:09'),
(10,'the-witcher-3-wild-hunt','The Witcher 3: Wild Hunt',1,1,499.00,NULL,4.64,7301,2,60,'2015-05-18','The third game in a series, it holds nothing back from the player. Open world adventures of the renowned monster slayer Geralt of Rivia are now even on a larger scale. Following the source material more accurately, this time Geralt is trying to find the child of the prophecy, Ciri while making a quick coin from various contracts on the side. Great attention to the world building above all creates an immersive story, where your decisions will shape the world around you.\n\nCD Project Red are infamous for the amount of work they put into their games, and it shows, because aside from classic third-person action RPG base game they provided 2 massive DLCs with unique questlines and 16 smaller DLCs, containing extra quests and items.\n\nPlayers praise the game for its atmosphere and a wide open world that finds the balance between fantasy elements and realistic and believable mechanics, and the game deserved numerous awards for every aspect of the game, from music to direction.','PlayStation 5, Xbox Series S/X, macOS, PlayStation 4, Nintendo Switch, PC','CD PROJEKT RED','18+',NULL,3328,'the-witcher-3-wild-hunt','https://rawg.io/games/the-witcher-3-wild-hunt',92,'https://media.rawg.io/media/games/618/618c2031a07bbff6b4f611f10b6bcdbc.jpg',22411,'2026-12-10 11:51:20','2026-12-10 11:51:09'),
(11,'portal-2','Portal 2',6,1,199.00,NULL,4.57,6157,3,60,'2011-04-18','Portal 2 is a first-person puzzle game developed by Valve Corporation and released on April 19, 2011 on Steam, PS3 and Xbox 360. It was published by Valve Corporation in digital form and by Electronic Arts in physical form. \n\nIts plot directly follows the first game\'s, taking place in the Half-Life universe. You play as Chell, a test subject in a research facility formerly ran by the company Aperture Science, but taken over by an evil AI that turned upon its creators, GladOS. After defeating GladOS at the end of the first game but failing to escape the facility, Chell is woken up from a stasis chamber by an AI personality core, Wheatley, as the unkempt complex is falling apart. As the two attempt to navigate through the ruins and escape, they stumble upon GladOS, and accidentally re-activate her...\n\nPortal 2\'s core mechanics are very similar to the first game\'s ; the player must make their way through several test chambers which involve puzzles. For this purpose, they possess a Portal Gun, a weapon capable of creating teleportation portals on white surfaces. This seemingly simple mechanic and its subtleties coupled with the many different puzzle elements that can appear in puzzles allows the game to be easy to start playing, yet still feature profound gameplay. The sequel adds several new puzzle elements, such as gel that can render surfaces bouncy or allow you to accelerate when running on them.\n\nThe game is often praised for its gameplay, its memorable dialogue and writing and its aesthetic. Both games in the series are responsible for inspiring most puzzle games succeeding them, particularly first-person puzzle games. The series, its characters and even its items such as the portal gun and the companion cube have become a cultural icon within gaming communities.\n\nPortal 2 also features a co-op mode where two players take on the roles of robots being led through tests by GladOS, as well as an in-depth level editor.','PlayStation 3, PC, Xbox 360, Linux, macOS, Xbox One','Valve Software','10+',NULL,4200,'portal-2','https://rawg.io/games/portal-2',95,'https://media.rawg.io/media/games/2ba/2bac0e87cf45e5b508f227d281c9252a.jpg',21000,'2026-12-10 11:51:21','2026-12-10 11:51:09'),
(12,'counter-strike-global-offensive','Counter-Strike: Global Offensive',6,1,0.00,NULL,3.57,3652,4,60,'2012-08-21','Counter-Strike is a multiplayer phenomenon in its simplicity. No complicated narratives to explain the source of the conflict, no futuristic and alien threats, but counter-terrorists against terrorists. Arena shooter at its core, CS:GO provides you with various methods of disposing enemies and reliant on cooperation within the team. During the round of the classical clash mode, you will gradually receive currency to purchase different equipment. Each player can carry a primary weapon, secondary pistol, knife and a set of grenades, which all can change the battle if wielded by the skilled player. \r\nObjectives are clear and vary from map to map, from game mode to game mode. Stop the terrorists from planting explosives, stop the counter-terrorist from retrieving the hostages, kill everyone who isn’t you and just perform the best with.\r\nCS:GO is one of the major cybersport discipline, which makes playing it more exciting to some players. Aside from purchasing the game, CS:GO is infamous for its loot case system, that requires players to purchase keys, in order to open said cases. Customization items consist of weapon skins, weapon stickers, and sprays that do not affect gameplay and have purely visual value to the player.','PC, Linux, Xbox 360, PlayStation 3','Valve Software, Hidden Path Entertainment','18+',NULL,4291,'counter-strike-global-offensive','https://rawg.io/games/counter-strike-global-offensive',81,'https://media.rawg.io/media/games/736/73619bd336c894d6941d926bfd563946.jpg',18401,'2026-12-10 11:51:21','2026-12-10 11:51:09'),
(13,'portal','Portal',1,1,199.00,NULL,4.48,5068,5,60,'2007-10-09','Every single time you click your mouse while holding a gun, you expect bullets to fly and enemies to fall. But here you will try out the FPS game filled with environmental puzzles and engaging story. \r\nSilent template for your adventures, Chell, wakes up in a testing facility. She’s a subject of experiments on instant travel device, supervised by snarky and hostile GLaDOS.\r\nPlayers will have to complete the tests, room by room, expecting either reward, freedom or more tests. By using the gun, that shoots portals (Portal-Gun™), players will move blocks, travel great distance quickly and learn about your current situation, which is unraveled through environmental storytelling. What you will be told might be different from what you will see.\r\nWhite environments will guide the player’s portal placement, forcing them to pay attention to the surroundings.  Portal creates tension, allowing either solving puzzles at your own leisure or moving quickly, due to the time limit or threats.','macOS, PC, Android, PlayStation 3, Xbox 360, Linux','Valve Software, NVIDIA Lightspeed Studios','12+',NULL,13536,'portal','https://rawg.io/games/portal',90,'https://media.rawg.io/media/games/7fa/7fa0b586293c5861ee32490e953a4996.jpg',17905,'2026-12-10 11:51:22','2026-12-10 11:51:09'),
(14,'tomb-raider','Tomb Raider',1,1,299.00,NULL,4.06,4122,6,60,'2013-03-05','A cinematic revival of the series in its action third person form, Tomb Rider follows Lara in her least experience period of life – her youth. Heavily influenced by Naughty Dog’s “Uncharted”, the game is a mix of everything, from stealth and survival to combat and QTE action scenes.\r\nYoung Lara Croft arrives on the Yamatai, lost island near Japan, as the leader of the expedition in search of the Yamatai Kingdom, with a diverse team of specialists. But shipwreck postponed the successful arrival and seemingly forgotten island is heavily populated with hostile inhabitants, cultists of Solarii Brotherhood.\r\nThe game will be graphic at times, especially after failed QTE’s during some of the survival scenes, but overall players will enjoy classic action adventure, reminiscent of the beginning of the series. This game is not a direct sequel or continuation of existing sub-series within the franchise, but a reboot, setting up Tomb Raider to represent modern gaming experience.\r\nThe game has RPG elements and has a world, which you can explore during the story campaign and after the completion. As well as multiplayer mode, where 2 teams (4 scavengers and 4 survivors) are clashing in 3 game modes while using weapons and environments from the single-player campaign.','PlayStation 3, Xbox 360, macOS, PC','Crystal Dynamics','18+',NULL,5286,'tomb-raider','https://rawg.io/games/tomb-raider',86,'https://media.rawg.io/media/games/021/021c4e21a1824d2526f925eff6324653.jpg',17889,'2026-12-10 11:51:23','2026-12-10 11:51:09'),
(15,'left-4-dead-2','Left 4 Dead 2',1,1,199.00,NULL,4.10,3425,7,60,'2009-11-17','Cooperative survival continues with a different set of characters. New survivors are making their way through 5 campaigns with an added ability to play through the story of the first game as well, using not only expanded arsenal of 20 ranged and 10 melee weapons but improved AI Director. Your surroundings and weather will change; enemy and item placement will differ from map to map, from difficulty to difficulty. New unique special zombies, placed in the unlucky for the player spot, can end your run.\r\nHigh compatibility with community mods will allow you not only to add user-created maps but player models, enemy models, and even in-game music, which will help any player to create the unique experience on top of solid game mechanics.\r\nCompetitive multiplayer mods from arena survival to a head-on competition with another team of survivors are addictive and, in addition to the campaign, will provide you with hundreds of hours of game content.','Xbox 360, Linux, PC, macOS','Valve Software, Turtle Rock Studios','18+',NULL,12020,'left-4-dead-2','https://rawg.io/games/left-4-dead-2',89,'https://media.rawg.io/media/games/d58/d588947d4286e7b5e0e12e1bea7d9844.jpg',17554,'2026-12-10 11:51:30','2026-12-10 11:51:09'),
(16,'red-dead-redemption-2','Red Dead Redemption 2',1,1,1299.00,NULL,4.59,5598,8,60,'2018-10-26','America, 1899. The end of the wild west era has begun as lawmen hunt down the last remaining outlaw gangs. Those who will not surrender or succumb are killed. \r\n\r\nAfter a robbery goes badly wrong in the western town of Blackwater, Arthur Morgan and the Van der Linde gang are forced to flee. With federal agents and the best bounty hunters in the nation massing on their heels, the gang must rob, steal and fight their way across the rugged heartland of America in order to survive. As deepening internal divisions threaten to tear the gang apart, Arthur must make a choice between his own ideals and loyalty to the gang who raised him.\r\n\r\nFrom the creators of Grand Theft Auto V and Red Dead Redemption, Red Dead Redemption 2 is an epic tale of life in America at the dawn of the modern age.','PC, PlayStation 4, Xbox One','Rockstar Games','18+',NULL,28,'red-dead-redemption-2','https://rawg.io/games/red-dead-redemption-2',96,'https://media.rawg.io/media/games/511/5118aff5091cb3efec399c808f8c598f.jpg',17092,'2026-12-10 11:51:31','2026-12-10 11:51:09'),
(17,'the-elder-scrolls-v-skyrim','The Elder Scrolls V: Skyrim',1,1,799.00,NULL,4.42,4968,1,60,'2011-11-11','The fifth game in the series, Skyrim takes us on a journey through the coldest region of Cyrodiil. Once again player can traverse the open world RPG armed with various medieval weapons and magic, to become a hero of Nordic legends –Dovahkiin, the Dragonborn. After mandatory character creation players will have to escape not only imprisonment but a fire-breathing dragon. Something Skyrim hasn’t seen in centuries.','PlayStation 5, PlayStation 4, PC, Xbox One, Xbox Series S/X, Nintendo Switch','Bethesda Game Studios','18+',NULL,5679,'the-elder-scrolls-v-skyrim','https://rawg.io/games/the-elder-scrolls-v-skyrim',94,'https://media.rawg.io/media/games/7cf/7cfc9220b401b7a300e409e539c9afd5.jpg',16994,'2026-12-10 11:51:32','2026-12-10 11:51:09'),
(18,'half-life-2','Half-Life 2',1,1,199.00,NULL,4.47,4137,2,60,'2004-11-16','Gordon Freeman became the most popular nameless and voiceless protagonist in gaming history. He is painted as the most famous scientist and a hero within the world of Half-Life, and for a good reason. In the first game he saved the planet from alien invasion, this time, when the invasion is already begun, the world needs his help one more time. And you, as a player, will help this world to survive. This time Gordon arrives in City 17, ravaged and occupied by Combines, where he meets his old Black Mesa friends. \r\nWhat is different, aside from the overall design quality, is the use of Valve’s Source engine that not only expands on the fluidity of character model animations and movement but allows players to interact with a myriad of objects with the advanced and realistic (to an extent) physics. Classic Headcrab Zombies are revamped and have new variants that provide players with different threats. For a story-driven FPS, Half-Life 2 is unique in its plot delivery, and making in-game mechanics feel natural, be it platforming or driving.','PC, macOS, Xbox 360, Linux, Xbox, Android','Valve Software, NVIDIA Lightspeed Studios','18+',NULL,13537,'half-life-2','https://rawg.io/games/half-life-2',96,'https://media.rawg.io/media/games/b8c/b8c243eaa0fbac8115e0cdccac3f91dc.jpg',16202,'2026-12-10 11:51:33','2026-12-10 11:51:09'),
(19,'bioshock-infinite','BioShock Infinite',1,1,399.00,NULL,4.38,4190,3,60,'2013-03-26','The third game in the series, Bioshock takes the story of the underwater confinement within the lost city of Rapture and takes it in the sky-city of Columbia. Players will follow Booker DeWitt, a private eye with a military past; as he will attempt to wipe his debts with the only skill he’s good at – finding people. Aside from obvious story and style differences, this time Bioshock protagonist has a personality, character, and voice, no longer the protagonist is a silent man, trying to survive.\r\nOpen and bright level design of Columbia shows industrial colonial America in a seemingly endless carnival. But Bioshock is not famous for its visuals, but for its story.  Mystery and creative vision of Irrational Games invite players to uncover the secrets of Columbia’s leader - Zachary Comstock and save Elizabeth, the girl, that’s been locked up in the flying city since her birth.\r\nUnique weapons and mechanics of Vigor will make encounters different, helping players to adjust to the new found mobility and hook shot, making fights fast-paced and imaginative.','PlayStation 4, Xbox 360, Nintendo Switch, Linux, PC, PlayStation 3','Aspyr Media, 2K Australia, Irrational Games','18+',NULL,4062,'bioshock-infinite','https://rawg.io/games/bioshock-infinite',94,'https://media.rawg.io/media/games/fc1/fc1307a2774506b5bd65d7e8424664a7.jpg',16175,'2026-12-10 11:51:34','2026-12-10 11:51:09'),
(20,'borderlands-2','Borderlands 2',1,1,299.00,NULL,4.01,3334,4,60,'2012-09-18','Sequel to the 4-player cooperative FPS RPG Borderlands, where the new team of Vault Hunters arrives on the infamous planet Pandora in order to get the riches, hidden inside the Vault, and help to free the planet from the Handsome Jack, President of Hyperion. Clear out the endless waves and groups and marauders with various weapon types and character abilities.\r\nUnlike the first game, Borderlands 2 provided DLC not only expanding the world of Pandora with stand-alone story campaigns but adding 2 more characters. Now the main cast consists of Gunzerker Salvador(dual-wields guns at command), Siren Maya (holds and paralyzes the enemy), Commando Axton (summons turrets) and Zer0 the Assasin (invisible sniper ninja). But with the DLC players can try out summoning giant flying robots with Gaige the Mechromancer and Krieg the Psycho. \r\nMost of the game charm and popularity of Borderlands 2 comes from the supporting cast and the personalities of the NPC, making this fast-paced shooter with optional cover stand out.','PlayStation 3, macOS, PC, Android, Linux, PS Vita','Aspyr Media, 2K, Gearbox Software, Sony Computer Entertainment America','18+',NULL,802,'borderlands-2','https://rawg.io/games/borderlands-2',89,'https://media.rawg.io/media/games/49c/49c3dfa4ce2f6f140cc4825868e858cb.jpg',16070,'2026-12-10 11:51:35','2026-12-10 11:51:09'),
(21,'life-is-strange-episode-1-2','Life is Strange',7,1,499.00,NULL,4.12,3793,5,60,'2015-01-29','Interactive storytelling and plot-heavy games gained popularity, and “Life is Strange” arrived as teen mystery adventure. The plot will go through the life of Maxine, a teenager in possession of curious power, allowing her to stop and rewind time, in order to manipulate her surroundings. Max, after the reunion with her friend Chloe, is on the path to uncovering the secrets of Arcadia Bay. Players will have to deal with puzzle solving through the fetch quests, in order to change the world around them. \nThe game puts players in situations, where they’re forced to make a moral choice, going through the decision which may have short-term or long-term consequences. Every choice made by the player will trigger the butterfly effect, surrounding the first playthrough of the game with a lot of emotional struggle, thoughtfully crafted by the developers at Dontnod Entertainment. Life is Strange is third person adventure game, where players might seem just as an observer of the stories, unfolding in front of them.','iOS, PC, Linux, PlayStation 3, macOS, Xbox 360','DONTNOD Entertainment','18+',NULL,3439,'life-is-strange-episode-1-2','https://rawg.io/games/life-is-strange-episode-1-2',83,'https://media.rawg.io/media/games/562/562553814dd54e001a541e4ee83a591c.jpg',15968,'2026-12-10 11:51:36','2026-12-10 11:51:09'),
(22,'bioshock','BioShock',1,1,299.00,NULL,4.36,3383,6,60,'2007-08-21','FPS with RPG elements, Bioshock invites players to experience horrors of underwater isolation in the city of Rapture, the failed project of the better future. After surviving the plane crash, the protagonist has only one way to go – to the giant lighthouse that opens a way to the underwater utopia. Players will have to unravel the complicated history of Rapture, relying only on themselves, their guns and Plasmids, a mystical substance, that allows it’s user to obtain near magical abilities.\r\nThe atmosphere of isolation and threat is conveyed through the environmental sounds, subtle electrical buzzing and audio logs, telling the story of societal decay and despair. Players will shape the story, making moral choices along their way, saving Little Sisters or extracting ADAM, the mystical fuel for your abilities. While exploring the underwater city, players will complete missions for the last sane inhabitants of Rapture, while fending off the less fortunate ones.','PlayStation 3, macOS, PC, Xbox 360','Digital Extremes, 2K Australia, 2K Marin, Irrational Games, 2K China','18+',NULL,4286,'bioshock','https://rawg.io/games/bioshock',96,'https://media.rawg.io/media/games/bc0/bc06a29ceac58652b684deefe7d56099.jpg',14822,'2026-12-10 11:51:42','2026-12-10 11:51:09'),
(23,'god-of-war-2','God of War (2018)',1,1,599.00,NULL,4.53,5236,7,60,'2018-04-20','It is a new beginning for Kratos. Living as a man outside the shadow of the gods, he ventures into the brutal Norse wilds with his son Atreus, fighting to fulfill a deeply personal quest. \r\n\r\nHis vengeance against the Gods of Olympus years behind him, Kratos now lives as a man in the realm of Norse Gods and monsters. It is in this harsh, unforgiving world that he must fight to survive… And teach his son to do the same. This startling reimagining of God of War deconstructs the core elements that defined the series—satisfying combat; breathtaking scale; and a powerful narrative—and fuses them anew. \r\n\r\nKratos is a father again. As mentor and protector to Atreus, a son determined to earn his respect, he is forced to deal with and control the rage that has long defined him while out in a very dangerous world with his son. \r\n\r\nFrom the marble and columns of ornate Olympus to the gritty forests, mountains, and caves of Pre-Viking Norse lore, this is a distinctly new realm with its own pantheon of creatures, monsters, and gods. With an added emphasis on discovery and exploration, the world will draw players in to explore every inch of God of War’s breathtakingly threatening landscape—by far the largest in the franchise. \r\n\r\nWith an over the shoulder free camera that brings the player closer to the action than ever before, fights in God of War mirror the pantheon of Norse creatures Kratos will face: grand, gritty, and grueling. A new main weapon and new abilities retain the defining spirit of God of War while presenting a vision of violent conflict that forges new ground in the genre','PC, PlayStation 4','Santa Monica Studio','18+',NULL,58175,'god-of-war-2','https://rawg.io/games/god-of-war-2',94,'https://media.rawg.io/media/games/4be/4be6a6ad0364751a96229c56bf69be59.jpg',14720,'2026-12-10 11:51:43','2026-12-10 11:51:09'),
(24,'destiny-2','Destiny 2',1,1,0.00,NULL,3.52,2676,8,60,'2017-09-06','Destiny 2 is an online multiplayer first-person shooter. You take on the role of a Guardian that needs to protect the last city on Earth from alien invaders. The game follows its predecessor, Destiny. The goal of the game is to return the Light that was stolen from the Guardians by the aliens.\nDestiny 2 features two main activity types: player versus environment and player versus player. PvE is focused on exploration, story missions interaction with NPCs and side quests. PvP features 4v4 team matches in different modes. The game also allows taking part in group missions, such as three-player strikes and six-player raids.\nDestiny 2 has a strong RPG aspect that includes character customization and development. There are three classes in the game - Warlock, Hunter, and Titan; they provide different playstyles depending on their specialization and unique abilities. To develop the character you can gain experience points completing the story and side missions.','PlayStation 4, Xbox One, PC, Web, Xbox Series S/X, PlayStation 5','Bungie','12+',NULL,32,'destiny-2','https://rawg.io/games/destiny-2',82,'https://media.rawg.io/media/games/34b/34b1f1850a1c06fd971bc6ab3ac0ce0e.jpg',14603,'2026-12-10 11:51:44','2026-12-10 11:51:09'),
(25,'fallout-4','Fallout 4',1,1,599.00,NULL,3.81,3452,1,60,'2015-11-09','The fourth game in the post-apocalyptic action RPG series from Bethesda studious brings players back to the retro-future. After customizing the facial features of the character, players will be admitted to the Vault 111 with their family, and tricked into entering the cryogenic capsule. After the rude awakening after the unknown amount of time has passed, the child is separated from the parents and the loving partner is killed in front of them – the main quest is settled. Now there’s only the giant open world to explore. Fallout 4 introduces the mechanics of settlement building, where players can build their own little town. Gathering material for crafting and building brings more “survival” elements into the old formula. Within their own settlements, players will be able to build all needed utilities, from storage spaces to power armor stations. Visual upgrade from the previous game brings life to what used to be brown wastelands, now filled with details and color.','PlayStation 4, PC, PlayStation 5, Xbox One','Bethesda Game Studios','18+',NULL,3070,'fallout-4','https://rawg.io/games/fallout-4',84,'https://media.rawg.io/media/games/d82/d82990b9c67ba0d2d09d4e6fa88885a7.jpg',14366,'2026-12-10 11:51:46','2026-12-10 11:51:09'),
(26,'limbo','Limbo',1,1,99.00,NULL,4.14,3413,2,60,'2010-07-21','This popular 2D puzzle-platformer creates the atmosphere of isolation, where the player alone can guide the nameless protagonist to his destination. Hostile environments and one-hit deaths may seem difficult, but the game implements a fair amount of checkpoints. The monochrome color palette showcases cartoony proportions of every living thing while making lack of details threatening. Limbo shows you exactly what you encounter, but never how it looks.\n\nLimbo uses the atmosphere and sound design of the horror genre while avoiding tropes of the modern horror games. The overarching theme and unique style compensated for the rather short game with an abrupt ending, making Limbo one of the most impactful games for the genre.\n\nThe simple controls and easy-to-pick-up mechanics help to make a clear distinction, which part of the stage players can interact with, and which part can lead to the quick death. Even though the game is in black and white, this separation is intuitive and natural, so the player would know exactly where to go or what to do.','PC, Android, PS Vita, PlayStation 4, PlayStation 3, Xbox 360','Double Eleven, Playdead, 鱼俞','12+',NULL,1030,'limbo','https://rawg.io/games/limbo',88,'https://media.rawg.io/media/games/942/9424d6bb763dc38d9378b488603c87fa.jpg',14190,'2026-12-10 11:51:48','2026-12-10 11:51:09'),
(27,'payday-2','PAYDAY 2',1,1,149.00,NULL,3.52,2253,3,60,'2013-08-13','The gang is back, and they have bigger and better plans. Objective based cooperative FPS became more complicated. The classic group of Hoxton, Dallas, Chains and Wolf got reinforcement, and now Payday Gang consists of 21 heisters, some of which are based on movie characters or even Youtubers. Players will be able to customize their own private arsenal, their masks, and skills, to complete the missions in their own way, be it stealthy sneak-in or full frontal assault. After completing missions, players will receive EXP points, money and a chance to get a special item that can be a gun modification, mask or a safe containing weapon skins.\r\nPayday 2 is a multiplayer game, meaning, that even during offline missions players will be followed by AI characters, whose loadouts, masks and perks can be customized as well. This game has been supported by the developers for many years, and amount of DLC speaks plenty of their dedication to the player base.','Linux, PC, Xbox One','505 Games, OVERKILL Software','18+',NULL,3939,'payday-2','https://rawg.io/games/payday-2',79,'https://media.rawg.io/media/games/73e/73eecb8909e0c39fb246f457b5d6cbbe.jpg',14173,'2026-12-10 11:51:48','2026-12-10 11:51:09'),
(28,'doom','DOOM (2016)',1,1,599.00,NULL,4.38,3647,4,60,'2016-05-12','Return of the classic FPS, Doom (2016) acts as a reboot of the series and brings back the Doomslayer, protagonist of the original Doom games. In order to solve the energy crisis, humanity learned to harvest the energy from Hell, and when something went wrong and a demon invasion has started, it’s up to the player to control the Doomslayer and destroy the evil.\n\nDoom is a fast-paced game that restores the concept of instant health packs and leaves the player against armies of Hell with no cover, no health regeneration, or help from anyone. After damaging monsters enough, they will start glowing, which will allow players to perform glory kills to restore some health. While exploring the levels, players will come across secrets, collectible items, or upgrade points for the weapons and armor. The single-player campaign silent protagonist has a noticeable personality. He gets visibly annoyed and angry in his actions during expository cutscenes and forces his way through the game. Multiplayer maps gather players in Deathmatch/”king-of-the-hill” type game modes, with all the weapons from the single-player campaign.','PC, PlayStation 4, Nintendo Switch, Xbox One','Bethesda Softworks, id Software, Panic Button, Tango Gameworks, Escalation Studios, Certain Affinity, Digital Domain, Ba','18+',NULL,2454,'doom','https://rawg.io/games/doom',85,'https://media.rawg.io/media/games/587/587588c64afbff80e6f444eb2e46f9da.jpg',14102,'2026-12-10 11:51:49','2026-12-10 11:51:09'),
(29,'team-fortress-2','Team Fortress 2',1,1,0.00,NULL,3.68,2939,5,60,'2007-10-10','TF2 is an objective based arena shooter with unique characters, representing different classes, acting as a staple of casual and competitive gaming for Steam. Dozens of different maps and game modes are trying to keep this game alive, after all the years it was available. Each character has a vast arsenal that can be accessed through completing in-game achievements, randomly receiving them from loot-boxes within the game, crafting them or just buying and trading items on the Steam Market. \r\nFor players, that\'s not into the direct clash with players from the enemy team, Team Fortress 2 introduced a PvE mode, which is wave defense from the mirrored robotic opponents that have qualities of some of the playable classes. \r\nEvery update and introduction, made over years, provided a lot of entertainment In the form of comic books an short animated videos, creating and explaining a story behind endless clashes for resources, briefcases or pure domination.','Linux, macOS, PC','Valve Software','18+',NULL,11859,'team-fortress-2','https://rawg.io/games/team-fortress-2',92,'https://media.rawg.io/media/games/46d/46d98e6910fbc0706e2948a7cc9b10c5.jpg',14077,'2026-12-10 11:51:50','2026-12-10 11:51:09'),
(30,'terraria','Terraria',1,1,199.00,NULL,4.08,2486,6,60,'2011-05-16','Terraria is a 2D action adventure sandbox game, where players create a character and gather resources in order to gradually craft stronger weapons and armor. Players create randomly generated maps that contain different locations within it, and by gathering specific resources and triggering special events, players will fight one of the many in-game bosses. Created characters can be played on different maps.\r\nThe game introduces hundreds of unique items that can be found across the entirety of the map, some of which may not even be encountered. \r\nTerraria have many different Biomes and areas with distinct visuals, containing resources and enemies unique to this biome. After gathering materials, players can craft furniture, and build settlements and houses, since after completing events or finding specific items NPCs will start to arrive, and will require player’s protection. Terraria can be played on three difficulties and has a large modding community.','Xbox 360, Wii U, Nintendo 3DS, Xbox One, PlayStation 4, iOS','Engine Software, Codeglue, Pipeworks Studio, Re-Logic','12+',NULL,422,'terraria','https://rawg.io/games/terraria',81,'https://media.rawg.io/media/games/f46/f466571d536f2e3ea9e815ad17177501.jpg',13572,'2026-12-10 11:51:51','2026-12-10 11:51:09'),
(31,'grand-theft-auto-iv','Grand Theft Auto IV',1,1,499.00,NULL,4.26,3127,7,60,'2008-04-29','Every crime story is a story of a search for success. The player will become Niko Bellic, immigrant arriving at the Liberty City to reunite with his cousin Roman and find the man that betrayed him and his army unit fifteen years prior to the events of the game. While protecting his cousin, Niko has to deal with loan sharks, Russian mobsters, and other gangs. After the third game, GTA brought more realism to the player, in order to make the city and its people look more believable. Street vendors on every corner will sell food that replenishes health, bars with playable dart boards, bowling alleys and even comedy clubs and movie theatres. Open world will allow players not only hang out with important NPC in order to receive bonuses and unlocks but taking girls on the dates as well, to help Niko settle. Multiplayer mode allows up to 32 players to explore the copy of the single-player city and initiate multiplayer activities, like races or Deathmatches.','PC, Xbox 360, PlayStation 3, Xbox One','Rockstar North','18+',NULL,4459,'grand-theft-auto-iv','https://rawg.io/games/grand-theft-auto-iv',95,'https://media.rawg.io/media/games/4a0/4a0a1316102366260e6f38fd2a9cfdce.jpg',13275,'2026-12-10 11:51:51','2026-12-10 11:51:09'),
(32,'dota-2','Dota 2',1,1,0.00,NULL,3.07,2870,8,60,'2013-07-09','What used to be an unofficial modded map for the Warcraft 3, ended up being the most budgeted cybersport discipline, gathering millions of people to watch annual international championships.\nMOBA genre started with the DOTA, Defense of the Ancients, which can be efficiently described as 5 vs 5 top-down action strategy game, during which players are tasked to destroy the enemy core while protecting their own.\nPlayers can pick out of the roster of 112 heroes and battle on the single map while taking advantage of field vision, resources and item build that can either make heroes stronger or disable the enemy. DOTA 2 is still active, and receives updates weekly, reshaping metas and refreshing game balance, if by any chance some heroes became unreasonably strong. Each hero has not only a unique set of abilities but is fully customizable, through getting items for heroes after matches of through the trade. Not only heroes but terrain, couriers, that deliver items for you and even match announcers, that can be voiced by heroes, professional casters of just memorable characters from other forms of media.','Linux, macOS, PC','Valve Software',NULL,NULL,10213,'dota-2','https://rawg.io/games/dota-2',90,'https://media.rawg.io/media/games/6fc/6fcf4cd3b17c288821388e6085bb0fc9.jpg',13218,'2026-12-10 11:51:53','2026-12-10 11:51:09');
/*!40000 ALTER TABLE `games` ENABLE KEYS */;
UNLOCK TABLES;
DROP TABLE IF EXISTS `genres`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `genres` (
  `id` tinyint(3) unsigned NOT NULL AUTO_INCREMENT,
  `name` varchar(40) NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_genres_name` (`name`)
) ENGINE=InnoDB AUTO_INCREMENT=8 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

LOCK TABLES `genres` WRITE;
/*!40000 ALTER TABLE `genres` DISABLE KEYS */;
INSERT INTO `genres` VALUES
(1,'Екшн'),
(7,'Пригоди'),
(3,'Стратегія'),
(6,'Шутер');
/*!40000 ALTER TABLE `genres` ENABLE KEYS */;
UNLOCK TABLES;
DROP TABLE IF EXISTS `library`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `library` (
  `user_id` int(10) unsigned NOT NULL,
  `game_id` int(10) unsigned NOT NULL,
  `activated_at` datetime NOT NULL DEFAULT current_timestamp(),
  `status` enum('new','playing','completed') NOT NULL DEFAULT 'new',
  `user_rating` tinyint(3) unsigned DEFAULT NULL,
  `note` varchar(500) DEFAULT NULL,
  `updated_at` datetime NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  PRIMARY KEY (`user_id`,`game_id`),
  KEY `fk_library_game` (`game_id`),
  CONSTRAINT `fk_library_game` FOREIGN KEY (`game_id`) REFERENCES `games` (`id`) ON DELETE CASCADE,
  CONSTRAINT `fk_library_user` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

LOCK TABLES `library` WRITE;
/*!40000 ALTER TABLE `library` DISABLE KEYS */;
/*!40000 ALTER TABLE `library` ENABLE KEYS */;
UNLOCK TABLES;
DROP TABLE IF EXISTS `messages`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `messages` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `sender_id` int(10) unsigned NOT NULL,
  `recipient_id` int(10) unsigned NOT NULL,
  `body` varchar(1000) NOT NULL,
  `is_read` tinyint(1) NOT NULL DEFAULT 0,
  `created_at` datetime NOT NULL DEFAULT current_timestamp(),
  PRIMARY KEY (`id`),
  KEY `idx_messages_pair` (`sender_id`,`recipient_id`,`id`),
  KEY `idx_messages_recipient` (`recipient_id`,`is_read`),
  CONSTRAINT `fk_messages_recipient` FOREIGN KEY (`recipient_id`) REFERENCES `users` (`id`) ON DELETE CASCADE,
  CONSTRAINT `fk_messages_sender` FOREIGN KEY (`sender_id`) REFERENCES `users` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

LOCK TABLES `messages` WRITE;
/*!40000 ALTER TABLE `messages` DISABLE KEYS */;
/*!40000 ALTER TABLE `messages` ENABLE KEYS */;
UNLOCK TABLES;
DROP TABLE IF EXISTS `notifications`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `notifications` (
  `id` int(10) unsigned NOT NULL AUTO_INCREMENT,
  `user_id` int(10) unsigned NOT NULL,
  `type` varchar(24) NOT NULL DEFAULT 'info',
  `title` varchar(160) NOT NULL,
  `message` varchar(500) NOT NULL,
  `link` varchar(190) DEFAULT NULL,
  `is_read` tinyint(1) NOT NULL DEFAULT 0,
  `created_at` datetime NOT NULL DEFAULT current_timestamp(),
  PRIMARY KEY (`id`),
  KEY `idx_notif_user` (`user_id`,`is_read`,`created_at`),
  CONSTRAINT `fk_notif_user` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

LOCK TABLES `notifications` WRITE;
/*!40000 ALTER TABLE `notifications` DISABLE KEYS */;
/*!40000 ALTER TABLE `notifications` ENABLE KEYS */;
UNLOCK TABLES;
DROP TABLE IF EXISTS `order_items`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `order_items` (
  `id` int(10) unsigned NOT NULL AUTO_INCREMENT,
  `order_id` int(10) unsigned NOT NULL,
  `game_id` int(10) unsigned NOT NULL,
  `qty` smallint(5) unsigned NOT NULL DEFAULT 1,
  `price` decimal(10,2) NOT NULL,
  PRIMARY KEY (`id`),
  KEY `idx_items_order` (`order_id`),
  KEY `fk_items_game` (`game_id`),
  CONSTRAINT `fk_items_game` FOREIGN KEY (`game_id`) REFERENCES `games` (`id`),
  CONSTRAINT `fk_items_order` FOREIGN KEY (`order_id`) REFERENCES `orders` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

LOCK TABLES `order_items` WRITE;
/*!40000 ALTER TABLE `order_items` DISABLE KEYS */;
/*!40000 ALTER TABLE `order_items` ENABLE KEYS */;
UNLOCK TABLES;
DROP TABLE IF EXISTS `orders`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `orders` (
  `id` int(10) unsigned NOT NULL AUTO_INCREMENT,
  `number` varchar(20) NOT NULL,
  `user_id` int(10) unsigned NOT NULL,
  `total` decimal(10,2) NOT NULL,
  `status` enum('paid','pending','refunded') NOT NULL DEFAULT 'paid',
  `created_at` datetime NOT NULL DEFAULT current_timestamp(),
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_orders_number` (`number`),
  KEY `idx_orders_user` (`user_id`),
  CONSTRAINT `fk_orders_user` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

LOCK TABLES `orders` WRITE;
/*!40000 ALTER TABLE `orders` DISABLE KEYS */;
/*!40000 ALTER TABLE `orders` ENABLE KEYS */;
UNLOCK TABLES;
DROP TABLE IF EXISTS `platforms`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `platforms` (
  `id` tinyint(3) unsigned NOT NULL AUTO_INCREMENT,
  `name` varchar(40) NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_platforms_name` (`name`)
) ENGINE=InnoDB AUTO_INCREMENT=4 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

LOCK TABLES `platforms` WRITE;
/*!40000 ALTER TABLE `platforms` DISABLE KEYS */;
INSERT INTO `platforms` VALUES
(1,'PC'),
(3,'PlayStation'),
(2,'Xbox');
/*!40000 ALTER TABLE `platforms` ENABLE KEYS */;
UNLOCK TABLES;
DROP TABLE IF EXISTS `promos`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `promos` (
  `id` int(10) unsigned NOT NULL AUTO_INCREMENT,
  `code` varchar(32) NOT NULL,
  `percent` tinyint(3) unsigned NOT NULL,
  `active` tinyint(1) NOT NULL DEFAULT 1,
  `created_at` datetime NOT NULL DEFAULT current_timestamp(),
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_promos_code` (`code`),
  CONSTRAINT `chk_promos_percent` CHECK (`percent` between 1 and 90)
) ENGINE=InnoDB AUTO_INCREMENT=3 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

LOCK TABLES `promos` WRITE;
/*!40000 ALTER TABLE `promos` DISABLE KEYS */;
INSERT INTO `promos` VALUES
(1,'GV10',10,1,'2026-12-10 11:51:07'),
(2,'GV20',20,0,'2026-12-10 11:51:07');
/*!40000 ALTER TABLE `promos` ENABLE KEYS */;
UNLOCK TABLES;
DROP TABLE IF EXISTS `sessions`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `sessions` (
  `token` char(64) NOT NULL,
  `user_id` int(10) unsigned NOT NULL,
  `created_at` datetime NOT NULL DEFAULT current_timestamp(),
  `expires_at` datetime NOT NULL,
  PRIMARY KEY (`token`),
  KEY `idx_sessions_user` (`user_id`),
  CONSTRAINT `fk_sessions_user` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

LOCK TABLES `sessions` WRITE;
/*!40000 ALTER TABLE `sessions` DISABLE KEYS */;
/*!40000 ALTER TABLE `sessions` ENABLE KEYS */;
UNLOCK TABLES;
DROP TABLE IF EXISTS `support_tickets`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `support_tickets` (
  `id` int(10) unsigned NOT NULL AUTO_INCREMENT,
  `user_id` int(10) unsigned DEFAULT NULL,
  `email` varchar(190) NOT NULL,
  `subject` varchar(160) NOT NULL,
  `message` varchar(2000) NOT NULL,
  `status` enum('new','answered','closed') NOT NULL DEFAULT 'new',
  `reply` varchar(2000) DEFAULT NULL,
  `replied_by` int(10) unsigned DEFAULT NULL,
  `replied_at` datetime DEFAULT NULL,
  `created_at` datetime NOT NULL DEFAULT current_timestamp(),
  PRIMARY KEY (`id`),
  KEY `idx_support_status` (`status`,`created_at`),
  KEY `idx_support_user` (`user_id`),
  KEY `fk_support_admin` (`replied_by`),
  CONSTRAINT `fk_support_admin` FOREIGN KEY (`replied_by`) REFERENCES `users` (`id`) ON DELETE SET NULL,
  CONSTRAINT `fk_support_user` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

LOCK TABLES `support_tickets` WRITE;
/*!40000 ALTER TABLE `support_tickets` DISABLE KEYS */;
/*!40000 ALTER TABLE `support_tickets` ENABLE KEYS */;
UNLOCK TABLES;
DROP TABLE IF EXISTS `users`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `users` (
  `id` int(10) unsigned NOT NULL AUTO_INCREMENT,
  `email` varchar(190) NOT NULL,
  `password_hash` varchar(255) NOT NULL,
  `role` enum('user','admin') NOT NULL DEFAULT 'user',
  `balance` decimal(10,2) NOT NULL DEFAULT 0.00,
  `friend_code` char(10) DEFAULT NULL,
  `display_name` varchar(60) NOT NULL DEFAULT '',
  `avatar` varchar(20) NOT NULL DEFAULT 'q',
  `avatar_path` varchar(255) DEFAULT NULL,
  `avatar_updated_at` datetime DEFAULT NULL,
  `profile_frame` varchar(20) NOT NULL DEFAULT 'none',
  `profile_bio` varchar(500) DEFAULT NULL,
  `created_at` datetime NOT NULL DEFAULT current_timestamp(),
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_users_email` (`email`),
  UNIQUE KEY `uq_users_friend_code` (`friend_code`)
) ENGINE=InnoDB AUTO_INCREMENT=2 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

LOCK TABLES `users` WRITE;
/*!40000 ALTER TABLE `users` DISABLE KEYS */;
INSERT INTO `users` VALUES
(1,'admin@gamevault.ua','$2y$10$1zF03rmuOf/rN5fMvKYsqOMBjDccvZnDgaspMVGPVpXFk.V593Dpy','admin',0.00,'26389229','Адміністратор','q',NULL,NULL,'none',NULL,'2026-12-10 11:51:07');
/*!40000 ALTER TABLE `users` ENABLE KEYS */;
UNLOCK TABLES;
DROP TABLE IF EXISTS `v_games`;
/*!50001 DROP VIEW IF EXISTS `v_games`*/;
SET @saved_cs_client     = @@character_set_client;
SET character_set_client = utf8mb4;
/*!50001 CREATE VIEW `v_games` AS SELECT
 1 AS `id`,
  1 AS `slug`,
  1 AS `title`,
  1 AS `genre`,
  1 AS `genre_id`,
  1 AS `platform`,
  1 AS `platform_id`,
  1 AS `price`,
  1 AS `old_price`,
  1 AS `rating`,
  1 AS `reviews_count`,
  1 AS `cover`,
  1 AS `popularity`,
  1 AS `release_date`,
  1 AS `description`,
  1 AS `platform_detail`,
  1 AS `developer`,
  1 AS `age_rating`,
  1 AS `language`,
  1 AS `rawg_id`,
  1 AS `rawg_slug`,
  1 AS `rawg_url`,
  1 AS `metacritic`,
  1 AS `background_image`,
  1 AS `rawg_added`,
  1 AS `rawg_updated_at`,
  1 AS `tags` */;
SET character_set_client = @saved_cs_client;
/*!50001 DROP VIEW IF EXISTS `v_games`*/;
/*!50001 SET @saved_cs_client          = @@character_set_client */;
/*!50001 SET @saved_cs_results         = @@character_set_results */;
/*!50001 SET @saved_col_connection     = @@collation_connection */;
/*!50001 SET character_set_client      = utf8mb4 */;
/*!50001 SET character_set_results     = utf8mb4 */;
/*!50001 SET collation_connection      = utf8mb4_general_ci */;
/*!50001 CREATE ALGORITHM=UNDEFINED */
/*!50013 DEFINER=`root`@`localhost` SQL SECURITY DEFINER */
/*!50001 VIEW `v_games` AS select `g`.`id` AS `id`,`g`.`slug` AS `slug`,`g`.`title` AS `title`,`ge`.`name` AS `genre`,`g`.`genre_id` AS `genre_id`,`p`.`name` AS `platform`,`g`.`platform_id` AS `platform_id`,`g`.`price` AS `price`,`g`.`old_price` AS `old_price`,`g`.`rating` AS `rating`,`g`.`reviews_count` AS `reviews_count`,`g`.`cover` AS `cover`,`g`.`popularity` AS `popularity`,`g`.`release_date` AS `release_date`,`g`.`description` AS `description`,`g`.`platform_detail` AS `platform_detail`,`g`.`developer` AS `developer`,`g`.`age_rating` AS `age_rating`,`g`.`language` AS `language`,`g`.`rawg_id` AS `rawg_id`,`g`.`rawg_slug` AS `rawg_slug`,`g`.`rawg_url` AS `rawg_url`,`g`.`metacritic` AS `metacritic`,`g`.`background_image` AS `background_image`,`g`.`rawg_added` AS `rawg_added`,`g`.`rawg_updated_at` AS `rawg_updated_at`,(select group_concat(`t`.`tag` order by `t`.`tag` ASC separator ',') from `game_tags` `t` where `t`.`game_id` = `g`.`id`) AS `tags` from ((`games` `g` join `genres` `ge` on(`ge`.`id` = `g`.`genre_id`)) join `platforms` `p` on(`p`.`id` = `g`.`platform_id`)) */;
/*!50001 SET character_set_client      = @saved_cs_client */;
/*!50001 SET character_set_results     = @saved_cs_results */;
/*!50001 SET collation_connection      = @saved_col_connection */;
/*!40103 SET TIME_ZONE=@OLD_TIME_ZONE */;

/*!40101 SET SQL_MODE=@OLD_SQL_MODE */;
/*!40014 SET FOREIGN_KEY_CHECKS=@OLD_FOREIGN_KEY_CHECKS */;
/*!40014 SET UNIQUE_CHECKS=@OLD_UNIQUE_CHECKS */;
/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
/*M!100616 SET NOTE_VERBOSITY=@OLD_NOTE_VERBOSITY */;

