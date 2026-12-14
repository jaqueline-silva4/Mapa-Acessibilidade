-- MySQL dump 10.13  Distrib 8.0.46, for Linux (x86_64)
--
-- Host: localhost    Database: mapa_acessibilidade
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
-- Table structure for table `AccessibilityCategory`
--

DROP TABLE IF EXISTS `AccessibilityCategory`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `AccessibilityCategory` (
  `id` int NOT NULL AUTO_INCREMENT,
  `name` varchar(191) COLLATE utf8mb4_unicode_ci NOT NULL,
  `icon` varchar(191) COLLATE utf8mb4_unicode_ci NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `AccessibilityCategory_name_key` (`name`)
) ENGINE=InnoDB AUTO_INCREMENT=9 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `AccessibilityCategory`
--

LOCK TABLES `AccessibilityCategory` WRITE;
/*!40000 ALTER TABLE `AccessibilityCategory` DISABLE KEYS */;
INSERT INTO `AccessibilityCategory` VALUES (1,'Rampa','ramp'),(2,'Piso Tátil','tactile-paving'),(3,'Banheiro Adaptado','accessible-restroom'),(4,'Intérprete de Libras','sign-language'),(5,'Elevador','elevator'),(6,'Audiodescrição','audio-description'),(7,'Vaga Reservada','parking'),(8,'Sinalização em Braille','braille');
/*!40000 ALTER TABLE `AccessibilityCategory` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `AccessibilityImage`
--

DROP TABLE IF EXISTS `AccessibilityImage`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `AccessibilityImage` (
  `id` int NOT NULL AUTO_INCREMENT,
  `pointId` int NOT NULL,
  `imageUrl` varchar(191) COLLATE utf8mb4_unicode_ci NOT NULL,
  `altText` varchar(191) COLLATE utf8mb4_unicode_ci NOT NULL,
  `createdAt` datetime(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
  PRIMARY KEY (`id`),
  KEY `AccessibilityImage_pointId_idx` (`pointId`),
  CONSTRAINT `AccessibilityImage_pointId_fkey` FOREIGN KEY (`pointId`) REFERENCES `AccessibilityPoint` (`id`) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=10 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `AccessibilityImage`
--

LOCK TABLES `AccessibilityImage` WRITE;
/*!40000 ALTER TABLE `AccessibilityImage` DISABLE KEYS */;
INSERT INTO `AccessibilityImage` VALUES (1,1,'/uploads/points/eeb94bcd-70ae-4d3f-9140-2dfecf0d2aaa.jpg','Elevador de acessibilidade','2026-12-14 10:27:00.259'),(2,3,'/uploads/points/96b77e7b-c4c9-4c91-8c9c-12603cc5aa2c.jpg','Foto da entrada do banheiro adaptado.','2026-12-14 11:44:43.866'),(3,5,'/uploads/points/f2003cdb-4d08-463d-aca6-0e317879f33d.jpg','Vaga reservada para PCD.','2026-12-14 11:48:05.741'),(4,5,'/uploads/points/3154f74e-3c81-47a3-a8e3-2fab6da243a0.jpg','Placa sinalizadora de vaga para PCD.','2026-12-14 11:48:05.741'),(5,6,'/uploads/points/743eae34-b280-44b2-8ca6-43e7d02af311.jpg','Placa com sinalização em braile da planta do edifícil.','2026-12-14 11:49:37.678'),(6,7,'/uploads/points/72825768-47b9-4c0d-8a99-a61145dc5102.jpg','Rampa de concreto com corrimão.','2026-12-14 11:51:06.380'),(7,7,'/uploads/points/62b8aae7-006d-4e33-8a42-f1eba81539a2.jpg','Rampa de concreto com corrimão.','2026-12-14 11:51:06.380'),(8,8,'/uploads/points/b305475d-55e4-40a1-a845-2334f0f45e8a.jpg','Piso tátil.','2026-12-14 11:52:24.817'),(9,8,'/uploads/points/654ed05c-ef19-44f6-a1f8-33b052ae1ff3.jpg','Piso tátil.','2026-12-14 11:52:24.817');
/*!40000 ALTER TABLE `AccessibilityImage` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `AccessibilityPoint`
--

DROP TABLE IF EXISTS `AccessibilityPoint`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `AccessibilityPoint` (
  `id` int NOT NULL AUTO_INCREMENT,
  `institutionId` int NOT NULL,
  `categoryId` int NOT NULL,
  `title` varchar(191) COLLATE utf8mb4_unicode_ci NOT NULL,
  `description` text COLLATE utf8mb4_unicode_ci NOT NULL,
  `active` tinyint(1) NOT NULL DEFAULT '0',
  `reportCount` int NOT NULL DEFAULT '0',
  `createdAt` datetime(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
  `updatedAt` datetime(3) NOT NULL,
  PRIMARY KEY (`id`),
  KEY `AccessibilityPoint_institutionId_active_categoryId_idx` (`institutionId`,`active`,`categoryId`),
  KEY `AccessibilityPoint_categoryId_idx` (`categoryId`),
  CONSTRAINT `AccessibilityPoint_categoryId_fkey` FOREIGN KEY (`categoryId`) REFERENCES `AccessibilityCategory` (`id`) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT `AccessibilityPoint_institutionId_fkey` FOREIGN KEY (`institutionId`) REFERENCES `User` (`id`) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=9 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `AccessibilityPoint`
--

LOCK TABLES `AccessibilityPoint` WRITE;
/*!40000 ALTER TABLE `AccessibilityPoint` DISABLE KEYS */;
INSERT INTO `AccessibilityPoint` VALUES (1,2,5,'Elevador do Bloco João Gualberto Filho','Elevador destinado a pessoas com mobilidade reduzida.',1,0,'2026-12-14 10:27:00.259','2026-12-14 10:27:00.259'),(2,2,6,'Audiodescrição para pessoas com deficiência visual','Recurso de acessibilidade destinado a pessoas cegas ou com baixa visão, com o objetivo de proporcionar melhor compreensão de conteúdos visuais por meio da descrição verbal de imagens, elementos visuais, ambientes e informações relevantes. A solicitação do recurso pode ser realizada junto à equipe de atendimento da instituição.',1,0,'2026-12-14 11:42:51.382','2026-12-14 11:42:51.382'),(3,2,3,'Banheiro acessível para pessoas com deficiência ou mobilidade reduzida','Banheiro destinado ao atendimento de pessoas com deficiência ou mobilidade reduzida, proporcionando melhores condições de acessibilidade e segurança durante o uso. O espaço deve contar com adaptações que facilitem a circulação e a utilização das instalações sanitárias, incluindo barras de apoio e espaço adequado para transferência e movimentação de cadeirantes.',1,0,'2026-12-14 11:44:10.452','2026-12-14 11:44:43.866'),(4,2,4,'Serviço de interpretação em Língua Brasileira de Sinais (Libras)','A instituição disponibiliza atendimento acessível para pessoas surdas ou com deficiência auditiva, por meio de suporte em Língua Brasileira de Sinais (Libras). O serviço tem como objetivo facilitar a comunicação entre os usuários e os profissionais da instituição, contribuindo para um atendimento mais inclusivo e acessível. A disponibilidade do intérprete deve ser consultada previamente junto à equipe de atendimento.',1,0,'2026-12-14 11:45:34.102','2026-12-14 11:45:34.102'),(5,2,7,'Vaga de estacionamento reservada para pessoas com deficiência (PCD)','A instituição dispõe de vaga de estacionamento reservada para pessoas com deficiência ou mobilidade reduzida, localizada na área externa da instituição. O espaço é destinado a facilitar o acesso e proporcionar maior comodidade aos usuários que necessitam desse recurso de acessibilidade.',1,0,'2026-12-14 11:48:05.741','2026-12-14 11:48:05.741'),(6,2,8,'Sinalização tátil em Braille nas dependências da instituição','A instituição disponibiliza sinalização em Braille para auxiliar pessoas cegas ou com deficiência visual na identificação de ambientes e espaços. O recurso contribui para a orientação, localização e circulação com maior autonomia e segurança nas dependências da instituição.',1,0,'2026-12-14 11:49:37.678','2026-12-14 11:49:37.678'),(7,2,1,'Rampa de acesso para pessoas com deficiência ou mobilidade reduzida','A instituição dispõe de rampa de acesso destinada a facilitar a entrada e a circulação de pessoas com deficiência ou mobilidade reduzida, especialmente usuários de cadeira de rodas, pessoas idosas e pessoas com dificuldades de locomoção. O recurso proporciona melhores condições de acessibilidade e autonomia no deslocamento pelas dependências da instituição.',1,0,'2026-12-14 11:51:06.380','2026-12-14 11:51:06.380'),(8,2,2,'Piso tátil para orientação e direcionamento de pessoas com deficiência visual','A instituição dispõe de piso tátil destinado a auxiliar na orientação e na locomoção de pessoas cegas ou com baixa visão. O recurso permite identificar caminhos, mudanças de direção e possíveis obstáculos, contribuindo para uma circulação mais segura e autônoma nas dependências da instituição.',1,0,'2026-12-14 11:52:24.817','2026-12-14 11:52:24.817');
/*!40000 ALTER TABLE `AccessibilityPoint` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `AuditLog`
--

DROP TABLE IF EXISTS `AuditLog`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `AuditLog` (
  `id` int NOT NULL AUTO_INCREMENT,
  `adminId` int NOT NULL,
  `action` varchar(191) COLLATE utf8mb4_unicode_ci NOT NULL,
  `targetEntity` varchar(191) COLLATE utf8mb4_unicode_ci NOT NULL,
  `targetId` int NOT NULL,
  `details` text COLLATE utf8mb4_unicode_ci,
  `createdAt` datetime(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
  PRIMARY KEY (`id`),
  KEY `AuditLog_adminId_createdAt_idx` (`adminId`,`createdAt`),
  KEY `AuditLog_targetEntity_targetId_idx` (`targetEntity`,`targetId`),
  CONSTRAINT `AuditLog_adminId_fkey` FOREIGN KEY (`adminId`) REFERENCES `User` (`id`) ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `AuditLog`
--

LOCK TABLES `AuditLog` WRITE;
/*!40000 ALTER TABLE `AuditLog` DISABLE KEYS */;
/*!40000 ALTER TABLE `AuditLog` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `ContactMessage`
--

DROP TABLE IF EXISTS `ContactMessage`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `ContactMessage` (
  `id` int NOT NULL AUTO_INCREMENT,
  `reason` enum('QUESTION','REGISTRATION_REQUEST') COLLATE utf8mb4_unicode_ci NOT NULL,
  `name` varchar(191) COLLATE utf8mb4_unicode_ci NOT NULL,
  `email` varchar(191) COLLATE utf8mb4_unicode_ci NOT NULL,
  `phone` varchar(191) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `message` text COLLATE utf8mb4_unicode_ci NOT NULL,
  `status` enum('PENDING','ANSWERED') COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'PENDING',
  `createdAt` datetime(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
  PRIMARY KEY (`id`),
  KEY `ContactMessage_status_createdAt_idx` (`status`,`createdAt`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `ContactMessage`
--

LOCK TABLES `ContactMessage` WRITE;
/*!40000 ALTER TABLE `ContactMessage` DISABLE KEYS */;
/*!40000 ALTER TABLE `ContactMessage` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `FAQItem`
--

DROP TABLE IF EXISTS `FAQItem`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `FAQItem` (
  `id` int NOT NULL AUTO_INCREMENT,
  `category` enum('MAP','SCREEN_READERS','LIBRAS','GENERAL') COLLATE utf8mb4_unicode_ci NOT NULL,
  `question` varchar(191) COLLATE utf8mb4_unicode_ci NOT NULL,
  `answer` text COLLATE utf8mb4_unicode_ci NOT NULL,
  PRIMARY KEY (`id`),
  KEY `FAQItem_category_idx` (`category`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `FAQItem`
--

LOCK TABLES `FAQItem` WRITE;
/*!40000 ALTER TABLE `FAQItem` DISABLE KEYS */;
/*!40000 ALTER TABLE `FAQItem` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `Institution`
--

DROP TABLE IF EXISTS `Institution`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `Institution` (
  `id` int NOT NULL AUTO_INCREMENT,
  `name` varchar(191) COLLATE utf8mb4_unicode_ci NOT NULL,
  `unitName` varchar(191) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `cnpj` varchar(191) COLLATE utf8mb4_unicode_ci NOT NULL,
  `phone` varchar(191) COLLATE utf8mb4_unicode_ci NOT NULL,
  `email` varchar(191) COLLATE utf8mb4_unicode_ci NOT NULL,
  `description` text COLLATE utf8mb4_unicode_ci NOT NULL,
  `street` varchar(191) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `number` varchar(191) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `neighborhood` varchar(191) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `city` varchar(191) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `state` varchar(191) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `zipCode` varchar(191) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `latitude` double DEFAULT NULL,
  `longitude` double DEFAULT NULL,
  `logoUrl` varchar(191) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `coverUrl` varchar(191) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `floorPlanUrl` varchar(191) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `floorPlanAlt` varchar(191) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `customDomain` varchar(191) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `active` tinyint(1) NOT NULL DEFAULT '1',
  `userId` int NOT NULL,
  `createdAt` datetime(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
  `updatedAt` datetime(3) NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `Institution_cnpj_key` (`cnpj`),
  UNIQUE KEY `Institution_userId_key` (`userId`),
  UNIQUE KEY `Institution_customDomain_key` (`customDomain`),
  CONSTRAINT `Institution_userId_fkey` FOREIGN KEY (`userId`) REFERENCES `User` (`id`) ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=4 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `Institution`
--

LOCK TABLES `Institution` WRITE;
/*!40000 ALTER TABLE `Institution` DISABLE KEYS */;
INSERT INTO `Institution` VALUES (1,'Instituto Federal de Educação, Ciência e Tcenologia do Ceará','IFCE Campus Iguatu (Unidade Cajazeiras)','89907314000186','(88) 3581-0000','iguatu@ifce.edu.br','O IFCE Campus Iguatu é uma unidade pública e gratuita do Instituto Federal do Ceará, com origem em 1955 como Escola Agrotécnica Federal de Iguatu e integração ao IFCE em 2008. Dividido em duas unidades (Areias e Cajazeiras), ele reúne ensino técnico, graduação e pós-graduação com foco em pesquisa, extensão e formação voltada também às demandas regionais e agropecuárias.','Rod. Iguatu / Varzea Alegte, Km 5','sn','Cajazeiras','Iguatu','CE','63500000',-6.393748,-39.270064,'/uploads/institutions/4d35a5a9-bb44-4a5f-b20c-7155f5dae668.jpg','/uploads/institutions/6f11fe4a-1306-4648-81c1-5abb869d49e4.jpg','/uploads/institutions/9ce47947-3f2d-49eb-bf3d-524c84021f4d.png',NULL,NULL,1,2,'2026-12-14 00:30:09.806','2026-12-14 11:56:44.632'),(2,'Campus Multi-institucional Humberto Teixeira','URCA/UECE/FECLI/CENTEC','26896483000148','(88) 3581-1111','campushumbertoteixeira@ce.gov.br','O Campus Multi-institucional Humberto Teixeira é um polo público de ensino superior e tecnologia em Iguatu, na região Centro-Sul do Ceará, inaugurado em 2015 pelo Governo do Estado (via Secitece). É conhecido como um dos maiores complexos universitários do interior do Nordeste e se destaca por reunir mais de uma instituição no mesmo espaço.','Av. Dário Rabelo','sn','Vila Cidao','Iguatu','CE','63500000',-6.366783,-39.299591,'/uploads/institutions/e2686c85-03fe-42bc-b7f1-b3ebeb723f00.png','/uploads/institutions/6d4a2186-49b6-4edd-8830-c61b9c4c9162.webp',NULL,NULL,NULL,1,3,'2026-12-14 00:38:17.388','2026-12-14 00:42:03.884'),(3,'EEEP Amélia Figueiredo de Lavor','Escola Estadual','11451781000157','(88) 3400-0000','ameliafigueiredo@escola.ce.gov.br','A EEEP Amélia Figueiredo de Lavor é uma Escola Estadual de Educação Profissional da rede pública do Ceará (vinculada à CREDE 16), localizada em Iguatu, CE, que oferece ensino médio em tempo integral integrado a cursos técnicos.','R. Treze de Maio','SN','Planalto','Iguatu','CE','63500773',-6.351938,-39.293498,'/uploads/institutions/3cd7bbb5-7042-4f7a-950c-a72453a800de.png','/uploads/institutions/6b7cf81b-5095-4697-93df-540f2c8b5e21.jpg',NULL,NULL,NULL,1,4,'2026-12-14 00:47:36.184','2026-12-14 00:51:01.414');
/*!40000 ALTER TABLE `Institution` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `PasswordResetToken`
--

DROP TABLE IF EXISTS `PasswordResetToken`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `PasswordResetToken` (
  `id` int NOT NULL AUTO_INCREMENT,
  `userId` int NOT NULL,
  `token` varchar(191) COLLATE utf8mb4_unicode_ci NOT NULL,
  `expiresAt` datetime(3) NOT NULL,
  `used` tinyint(1) NOT NULL DEFAULT '0',
  `createdAt` datetime(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
  PRIMARY KEY (`id`),
  UNIQUE KEY `PasswordResetToken_token_key` (`token`),
  KEY `PasswordResetToken_userId_idx` (`userId`),
  CONSTRAINT `PasswordResetToken_userId_fkey` FOREIGN KEY (`userId`) REFERENCES `User` (`id`) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `PasswordResetToken`
--

LOCK TABLES `PasswordResetToken` WRITE;
/*!40000 ALTER TABLE `PasswordResetToken` DISABLE KEYS */;
/*!40000 ALTER TABLE `PasswordResetToken` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `Review`
--

DROP TABLE IF EXISTS `Review`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `Review` (
  `id` int NOT NULL AUTO_INCREMENT,
  `institutionId` int NOT NULL,
  `authorName` varchar(191) COLLATE utf8mb4_unicode_ci NOT NULL,
  `authorEmail` varchar(191) COLLATE utf8mb4_unicode_ci NOT NULL,
  `rating` int NOT NULL,
  `comment` text COLLATE utf8mb4_unicode_ci NOT NULL,
  `active` tinyint(1) NOT NULL DEFAULT '1',
  `createdAt` datetime(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
  PRIMARY KEY (`id`),
  KEY `Review_institutionId_active_createdAt_idx` (`institutionId`,`active`,`createdAt`),
  KEY `Review_institutionId_active_rating_idx` (`institutionId`,`active`,`rating`),
  CONSTRAINT `Review_institutionId_fkey` FOREIGN KEY (`institutionId`) REFERENCES `Institution` (`id`) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=5 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `Review`
--

LOCK TABLES `Review` WRITE;
/*!40000 ALTER TABLE `Review` DISABLE KEYS */;
INSERT INTO `Review` VALUES (1,1,'Paulo Ricardson','paulo@email.com',5,'O local dispõe de boa acessibilidade.',1,'2026-12-14 00:53:26.256'),(2,1,'Eduarda Marques','eduarda@email.com',4,'Local tem excelente acessibilidade, só precisa melhorar mais as rampas de acesso a alguns blocos.',1,'2026-12-14 00:55:30.096'),(3,2,'Roberta','roberta@email.com',5,'Campus dispões de excelente recursos de acessibilidade.',1,'2026-12-14 00:56:44.874'),(4,1,'Mickaelly Silva','mickaely@email.com',5,'Local dispões de excelentes recursos de acessibilidade.',1,'2026-12-14 00:59:07.302');
/*!40000 ALTER TABLE `Review` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `User`
--

DROP TABLE IF EXISTS `User`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `User` (
  `id` int NOT NULL AUTO_INCREMENT,
  `name` varchar(191) COLLATE utf8mb4_unicode_ci NOT NULL,
  `login` varchar(191) COLLATE utf8mb4_unicode_ci NOT NULL,
  `email` varchar(191) COLLATE utf8mb4_unicode_ci NOT NULL,
  `passwordHash` varchar(191) COLLATE utf8mb4_unicode_ci NOT NULL,
  `role` enum('ADMIN','INSTITUTION') COLLATE utf8mb4_unicode_ci NOT NULL,
  `status` enum('ACTIVE','INACTIVE','SUSPENDED') COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'ACTIVE',
  `isTemporaryPassword` tinyint(1) NOT NULL DEFAULT '0',
  `failedLoginAttempts` int NOT NULL DEFAULT '0',
  `lockedUntil` datetime(3) DEFAULT NULL,
  `createdAt` datetime(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
  `updatedAt` datetime(3) NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `User_login_key` (`login`),
  UNIQUE KEY `User_email_key` (`email`)
) ENGINE=InnoDB AUTO_INCREMENT=5 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `User`
--

LOCK TABLES `User` WRITE;
/*!40000 ALTER TABLE `User` DISABLE KEYS */;
INSERT INTO `User` VALUES (1,'Paulo Ricardson S. Costa','admin','dev.ricardson@gmail.com','$2b$10$PoL1EFmZCQTF3c0y0M6kjeEdVsMGzReUkenZE1Lymv45OQWXfTIIC','ADMIN','ACTIVE',0,0,NULL,'2026-12-14 00:19:36.455','2026-12-14 00:19:52.918'),(2,'Instituto Federal de Educação, Ciência e Tcenologia do Ceará','89907314000186','iguatu@ifce.edu.br','$2b$10$Kbk35TqeqhuL9xXp1QBeHORhpiUgWNITjUG1kDJcoGs8vPB0EA736','INSTITUTION','ACTIVE',0,0,NULL,'2026-12-14 00:30:09.801','2026-12-14 11:56:44.628'),(3,'Campus Multi-institucional Humberto Teixeira','26896483000148','campushumbertoteixeira@ce.gov.br','$2b$10$TgsjPtOqMVtByOLkFoFNnOcSA3j913i0Eub7XNmHte8Yqbmc4kD2i','INSTITUTION','ACTIVE',0,0,NULL,'2026-12-14 00:38:17.385','2026-12-14 00:42:03.880'),(4,'EEEP Amélia Figueiredo de Lavor','11451781000157','ameliafigueiredo@escola.ce.gov.br','$2b$10$lTR5OSUVMsk2uYaRU2lzYeM6GJMI4Ue3.yRJNmrUh8pSm4aU6VLai','INSTITUTION','ACTIVE',0,0,NULL,'2026-12-14 00:47:36.181','2026-12-14 00:51:01.410');
/*!40000 ALTER TABLE `User` ENABLE KEYS */;
UNLOCK TABLES;
/*!40103 SET TIME_ZONE=@OLD_TIME_ZONE */;

/*!40101 SET SQL_MODE=@OLD_SQL_MODE */;
/*!40014 SET FOREIGN_KEY_CHECKS=@OLD_FOREIGN_KEY_CHECKS */;
/*!40014 SET UNIQUE_CHECKS=@OLD_UNIQUE_CHECKS */;
/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
/*!40111 SET SQL_NOTES=@OLD_SQL_NOTES */;

-- Dump completed on 2026-12-14 23:46:12
