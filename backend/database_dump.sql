-- MySQL dump 10.13  Distrib 8.0.46, for Win64 (x86_64)
--
-- Host: localhost    Database: zariya_db
-- ------------------------------------------------------
-- Server version	8.0.46

/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!50503 SET NAMES utf8mb4 */;
/*!40103 SET @OLD_TIME_ZONE=@@TIME_ZONE */;
/*!40103 SET TIME_ZONE='+00:00' */;
/*!40014 SET @OLD_UNIQUE_CHECKS=@@UNIQUE_CHECKS, UNIQUE_CHECKS=0 */;
/*!40014 SET @OLD_FOREIGN_KEY_CHECKS=@@FOREIGN_KEY_CHECKS, FOREIGN_KEY_CHECKS=0 */;
/*!40101 SET @OLD_SQL_MODE=@@SQL_MODE, SQL_MODE='NO_AUTO_VALUE_ON_ZERO' */;
/*!40111 SET @OLD_SQL_NOTES=@@SQL_NOTES, SQL_NOTES=0 */;

--
-- Table structure for table `charities`
--

DROP TABLE IF EXISTS `charities`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `charities` (
  `charity_id` int NOT NULL AUTO_INCREMENT,
  `name` varchar(150) NOT NULL,
  `description` text,
  `category` varchar(50) DEFAULT NULL,
  `location` varchar(100) DEFAULT NULL,
  `rating` decimal(3,2) DEFAULT '0.00',
  `total_raised` decimal(12,2) DEFAULT '0.00',
  `goal_amount` decimal(12,2) DEFAULT NULL,
  `impact_description` text,
  `image_emoji` varchar(10) DEFAULT NULL,
  `image_url` varchar(255) DEFAULT '',
  PRIMARY KEY (`charity_id`)
) ENGINE=InnoDB AUTO_INCREMENT=21 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `charities`
--

LOCK TABLES `charities` WRITE;
/*!40000 ALTER TABLE `charities` DISABLE KEYS */;
INSERT INTO `charities` VALUES (1,'The Citizens Foundation','One of Pakistan\'s largest education NGOs, running schools in slums.','education','Karachi',4.90,0.00,5000000.00,'PKR 10,000 educates a child for one year.','?','https://via.placeholder.com/400x200?text=NGO'),(2,'Edhi Foundation','Ambulance service, orphanages, shelters - iconic Pakistani welfare.','health','Karachi',4.90,0.00,8000000.00,'PKR 5,000 provides ambulance fuel for a week.','?','https://via.placeholder.com/400x200?text=NGO'),(3,'WWF Pakistan','Environmental conservation, protecting mangroves and wildlife.','environment','Lahore',4.80,0.00,3000000.00,'PKR 2,000 plants 50 mangrove trees.','?','https://via.placeholder.com/400x200?text=NGO'),(4,'Saylani Welfare Trust','Food distribution, IT training, medical clinics.','poverty','Karachi',4.80,0.00,6000000.00,'PKR 1,000 feeds 50 families.','?','https://via.placeholder.com/400x200?text=NGO'),(5,'Pakistan Animal Welfare Society','Rescues and treats stray animals.','animals','Islamabad',4.70,0.00,1500000.00,'PKR 3,000 covers a dog\'s surgery.','?','https://via.placeholder.com/400x200?text=NGO'),(6,'Shaukat Khanum Hospital','Cancer hospital providing free treatment to the poor.','medical','Lahore',4.90,0.00,10000000.00,'PKR 50,000 funds one chemotherapy session.','?','https://via.placeholder.com/400x200?text=NGO'),(7,'Aurat Foundation','Women empowerment and legal aid.','poverty','Islamabad',4.60,0.00,2000000.00,'PKR 5,000 provides legal workshop for 50 women.','?','https://via.placeholder.com/400x200?text=NGO'),(8,'Chhipa Welfare Association','Ambulance, child protection, funeral services.','health','Karachi',4.80,0.00,4000000.00,'PKR 2,000 supports one ambulance shift.','?','https://via.placeholder.com/400x200?text=NGO'),(9,'JDC Welfare Organization','Food banks, medical camps, disaster relief.','poverty','Karachi',4.70,0.00,5000000.00,'PKR 1,500 feeds a family for a month.','??','https://via.placeholder.com/400x200?text=NGO'),(10,'Alkhidmat Foundation','Housing, education, healthcare for underprivileged.','poverty','Lahore',4.80,0.00,7000000.00,'PKR 20,000 builds a small home.','?','https://via.placeholder.com/400x200?text=NGO'),(11,'Mountain and Glacier Protection Organization','Environmental protection in northern areas.','environment','Gilgit',4.50,0.00,1200000.00,'PKR 5,000 removes 500kg plastic from glaciers.','??','https://via.placeholder.com/400x200?text=NGO'),(12,'Leprosy Relief Association Pakistan','Medical care for leprosy patients.','medical','Rawalpindi',4.70,0.00,800000.00,'PKR 2,000 provides medicine for a month.','?','https://via.placeholder.com/400x200?text=NGO'),(13,'Pakistan Bait-ul-Mal','Government social safety net, supporting widows and orphans.','poverty','Islamabad',4.60,0.00,9000000.00,'PKR 10,000 provides vocational training.','?','https://via.placeholder.com/400x200?text=NGO'),(14,'Blind Welfare Association','Education and rehabilitation for blind persons.','education','Lahore',4.70,0.00,1000000.00,'PKR 5,000 buys a Braille book set.','?','https://via.placeholder.com/400x200?text=NGO'),(15,'The Little Things','Animal shelter and adoption services.','animals','Karachi',4.80,0.00,600000.00,'PKR 1,000 vaccinates 5 animals.','?','https://via.placeholder.com/400x200?text=NGO'),(16,'Transparent Hands','Medical crowdfunding for surgeries.','medical','Lahore',4.90,0.00,5000000.00,'PKR 25,000 funds a cataract surgery.','??','https://via.placeholder.com/400x200?text=NGO'),(17,'Roshni Homes Trust','Shelter and education for street children.','education','Karachi',4.80,1000.00,3000000.00,'PKR 3,000 supports a child for one month.','?','https://via.placeholder.com/400x200?text=NGO'),(18,'Hunza Environmental Watch','Eco-tourism and waste management in Hunza.','environment','Hunza',4.70,200.00,900000.00,'PKR 1,000 buys a waste bin for a village.','??','https://via.placeholder.com/400x200?text=NGO'),(19,'Pakistan Red Crescent','Disaster response and blood donation camps.','health','Islamabad',4.80,0.00,2000000.00,'PKR 1,000 buys emergency first aid kits.','?','https://via.placeholder.com/400x200?text=NGO'),(20,'Karachi Down Syndrome Program','Therapy and education for children with Down syndrome.','medical','Karachi',4.90,0.00,1500000.00,'PKR 4,000 funds one therapy session.','?','https://via.placeholder.com/400x200?text=NGO');
/*!40000 ALTER TABLE `charities` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `donations`
--

DROP TABLE IF EXISTS `donations`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `donations` (
  `donation_id` int NOT NULL AUTO_INCREMENT,
  `user_id` int DEFAULT NULL,
  `charity_id` int DEFAULT NULL,
  `amount` decimal(10,2) DEFAULT NULL,
  `is_anonymous` tinyint(1) DEFAULT '0',
  `donation_date` timestamp NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`donation_id`),
  KEY `user_id` (`user_id`),
  KEY `charity_id` (`charity_id`),
  CONSTRAINT `donations_ibfk_1` FOREIGN KEY (`user_id`) REFERENCES `users` (`user_id`),
  CONSTRAINT `donations_ibfk_2` FOREIGN KEY (`charity_id`) REFERENCES `charities` (`charity_id`)
) ENGINE=InnoDB AUTO_INCREMENT=3 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `donations`
--

LOCK TABLES `donations` WRITE;
/*!40000 ALTER TABLE `donations` DISABLE KEYS */;
INSERT INTO `donations` VALUES (1,1,17,1000.00,0,'2026-05-05 20:46:12'),(2,2,18,200.00,0,'2026-05-06 17:51:59');
/*!40000 ALTER TABLE `donations` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `recommendations`
--

DROP TABLE IF EXISTS `recommendations`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `recommendations` (
  `rec_id` int NOT NULL AUTO_INCREMENT,
  `user_id` int DEFAULT NULL,
  `charity_id` int DEFAULT NULL,
  `score` decimal(5,2) DEFAULT NULL,
  `reason` varchar(255) DEFAULT NULL,
  `generated_date` timestamp NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`rec_id`),
  KEY `user_id` (`user_id`),
  KEY `charity_id` (`charity_id`),
  CONSTRAINT `recommendations_ibfk_1` FOREIGN KEY (`user_id`) REFERENCES `users` (`user_id`) ON DELETE CASCADE,
  CONSTRAINT `recommendations_ibfk_2` FOREIGN KEY (`charity_id`) REFERENCES `charities` (`charity_id`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=34 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `recommendations`
--

LOCK TABLES `recommendations` WRITE;
/*!40000 ALTER TABLE `recommendations` DISABLE KEYS */;
INSERT INTO `recommendations` VALUES (21,2,3,200.00,'Based on your support for environment','2026-05-06 17:51:59'),(22,2,11,200.00,'Based on your support for environment','2026-05-06 17:51:59'),(23,2,18,200.00,'Based on your support for environment','2026-05-06 17:51:59'),(24,6,9,2.00,'Popular in Pakistan','2026-05-23 16:37:03'),(25,6,19,2.00,'Popular in Pakistan','2026-05-23 16:37:03'),(26,6,10,2.00,'Popular in Pakistan','2026-05-23 16:37:03'),(27,6,11,2.00,'Popular in Pakistan','2026-05-23 16:37:03'),(28,6,14,2.00,'Popular in Pakistan','2026-05-23 16:37:03'),(29,6,15,2.00,'Popular in Pakistan','2026-05-23 16:37:03'),(30,6,13,2.00,'Popular in Pakistan','2026-05-23 16:37:03'),(31,6,4,2.00,'Popular in Pakistan','2026-05-23 16:37:03'),(32,6,17,2.00,'Popular in Pakistan','2026-05-23 16:37:03'),(33,6,2,2.00,'Popular in Pakistan','2026-05-23 16:37:03');
/*!40000 ALTER TABLE `recommendations` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `user_interests`
--

DROP TABLE IF EXISTS `user_interests`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `user_interests` (
  `interest_id` int NOT NULL AUTO_INCREMENT,
  `user_id` int DEFAULT NULL,
  `category` varchar(50) DEFAULT NULL,
  `weight` int DEFAULT '1',
  PRIMARY KEY (`interest_id`),
  UNIQUE KEY `unique_interest` (`user_id`,`category`),
  CONSTRAINT `user_interests_ibfk_1` FOREIGN KEY (`user_id`) REFERENCES `users` (`user_id`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=12 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `user_interests`
--

LOCK TABLES `user_interests` WRITE;
/*!40000 ALTER TABLE `user_interests` DISABLE KEYS */;
INSERT INTO `user_interests` VALUES (1,1,'education',2),(2,1,'health',1),(3,1,'poverty',1),(5,2,'education',1),(6,2,'health',1),(7,2,'poverty',1),(8,2,'environment',1),(9,6,'education',1),(10,6,'health',1),(11,6,'poverty',1);
/*!40000 ALTER TABLE `user_interests` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `users`
--

DROP TABLE IF EXISTS `users`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `users` (
  `user_id` int NOT NULL AUTO_INCREMENT,
  `full_name` varchar(100) NOT NULL,
  `email` varchar(100) NOT NULL,
  `password_hash` varchar(255) NOT NULL,
  `total_donated` decimal(12,2) DEFAULT '0.00',
  `created_at` timestamp NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`user_id`),
  UNIQUE KEY `email` (`email`)
) ENGINE=InnoDB AUTO_INCREMENT=7 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `users`
--

LOCK TABLES `users` WRITE;
/*!40000 ALTER TABLE `users` DISABLE KEYS */;
INSERT INTO `users` VALUES (1,'aunskhalid','aunsking9@gmail.com','$2b$10$zpCxGkpG4Rt/Gws3AMVJ0ehFNItkaHR9.UlsVzs3V44W2sbuptzxi',1000.00,'2026-05-05 20:45:35'),(2,'tuaha','aunskhalid49@gmail.com','$2b$10$oj6jVqHihdXpkmT2o2Ntquqp8ZqgfDPfC4.V0c0kMsRlMJfF/zsJC',200.00,'2026-05-06 17:51:29'),(6,'auns Khalid','aunsking1@gmail.com','$2b$10$R9iCbD8dX8boXarja2k6a.DfS.seuYjP3ZEUi4WnVLzGznOZJQmN.',0.00,'2026-05-23 16:37:03');
/*!40000 ALTER TABLE `users` ENABLE KEYS */;
UNLOCK TABLES;
/*!40103 SET TIME_ZONE=@OLD_TIME_ZONE */;

/*!40101 SET SQL_MODE=@OLD_SQL_MODE */;
/*!40014 SET FOREIGN_KEY_CHECKS=@OLD_FOREIGN_KEY_CHECKS */;
/*!40014 SET UNIQUE_CHECKS=@OLD_UNIQUE_CHECKS */;
/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
/*!40111 SET SQL_NOTES=@OLD_SQL_NOTES */;

-- Dump completed on 2026-05-24 21:51:28
