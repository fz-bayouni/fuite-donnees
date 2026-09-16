-- =====================================================================
--  ENQUÊTE — Base de données « fuitedonnees »
--  Un fichier confidentiel a été copié. À vous de trouver le responsable.
--
--  Exécutez ce script en entier dans MySQL Workbench avant de commencer.
--  N'ouvrez pas ce fichier pour chercher les réponses : ce serait dommage.
-- =====================================================================

DROP DATABASE IF EXISTS fuitedonnees;
CREATE DATABASE fuitedonnees;
USE fuitedonnees;

-- ---------------------------------------------------------------------
--  Tables
-- ---------------------------------------------------------------------

CREATE TABLE Service (
    NumService  INT,
    NomService  VARCHAR(50) NOT NULL,
    Etage       INT,
    PRIMARY KEY (NumService)
);

CREATE TABLE Employe (
    NumEmploye   INT,
    Nom          VARCHAR(50) NOT NULL,
    Prenom       VARCHAR(50) NOT NULL,
    NumService   INT,
    Poste        VARCHAR(50),
    DateEmbauche DATE,
    Email        VARCHAR(100),
    PRIMARY KEY (NumEmploye),
    FOREIGN KEY (NumService) REFERENCES Service(NumService)
);

CREATE TABLE Incident (
    NumIncident  INT,
    DateIncident DATE,
    TypeIncident VARCHAR(50),
    Description  VARCHAR(255),
    PRIMARY KEY (NumIncident)
);

CREATE TABLE Badge (
    NumBadge     VARCHAR(10),
    NumEmploye   INT,
    Actif        VARCHAR(5),
    PRIMARY KEY (NumBadge),
    FOREIGN KEY (NumEmploye) REFERENCES Employe(NumEmploye)
);

CREATE TABLE AccesBatiment (
    NumAcces    INT,
    NumBadge    VARCHAR(10),
    DateAcces   DATE,
    HeureAcces  VARCHAR(5),
    Porte       VARCHAR(30),
    PRIMARY KEY (NumAcces),
    FOREIGN KEY (NumBadge) REFERENCES Badge(NumBadge)
);

CREATE TABLE ConnexionVPN (
    NumConnexion  INT,
    NumEmploye    INT,
    DateConnexion DATE,
    HeureConnexion VARCHAR(5),
    AdresseIP     VARCHAR(20),
    PRIMARY KEY (NumConnexion),
    FOREIGN KEY (NumEmploye) REFERENCES Employe(NumEmploye)
);

CREATE TABLE AccesFichier (
    NumJournal   INT,
    NumEmploye   INT,
    NomFichier   VARCHAR(80),
    DateAcces    DATE,
    HeureAcces   VARCHAR(5),
    Action       VARCHAR(20),
    PRIMARY KEY (NumJournal),
    FOREIGN KEY (NumEmploye) REFERENCES Employe(NumEmploye)
);

CREATE TABLE EmailSortant (
    NumEmail      INT,
    NumEmploye    INT,
    Destinataire  VARCHAR(100),
    DateEnvoi     DATE,
    HeureEnvoi    VARCHAR(5),
    TailleMo      DECIMAL(6,2),
    PRIMARY KEY (NumEmail),
    FOREIGN KEY (NumEmploye) REFERENCES Employe(NumEmploye)
);

-- ---------------------------------------------------------------------
--  Services
-- ---------------------------------------------------------------------

INSERT INTO Service (NumService, NomService, Etage) VALUES
(1, 'Comptabilite',   2),
(2, 'Commercial',     3),
(3, 'Informatique',   1),
(4, 'Ressources Humaines', 2),
(5, 'Direction',      4);

-- ---------------------------------------------------------------------
--  Employés
-- ---------------------------------------------------------------------

INSERT INTO Employe (NumEmploye, Nom, Prenom, NumService, Poste, DateEmbauche, Email) VALUES
( 1, 'Amrani',    'Khalil',   3, 'Administrateur systeme', '2019-03-11', 'k.amrani@societe.ma'),
( 2, 'Bensaid',   'Nora',     1, 'Comptable',              '2021-06-02', 'n.bensaid@societe.ma'),
( 3, 'Chraibi',   'Omar',     2, 'Commercial',             '2020-09-15', 'o.chraibi@societe.ma'),
( 4, 'Doukkali',  'Salma',    4, 'Chargee de recrutement', '2022-01-20', 's.doukkali@societe.ma'),
( 5, 'El Idrissi','Youssef',  3, 'Developpeur',            '2023-04-03', 'y.elidrissi@societe.ma'),
( 6, 'Fassi',     'Meryem',   1, 'Chef comptable',         '2018-11-27', 'm.fassi@societe.ma'),
( 7, 'Guerraoui', 'Anas',     2, 'Commercial',             '2024-02-12', 'a.guerraoui@societe.ma'),
( 8, 'Hakimi',    'Latifa',   5, 'Assistante de direction','2017-05-08', 'l.hakimi@societe.ma'),
( 9, 'Ismaili',   'Rachid',   3, 'Technicien reseau',      '2022-08-19', 'r.ismaili@societe.ma'),
(10, 'Jaidi',     'Hanane',   4, 'Gestionnaire paie',      '2021-10-05', 'h.jaidi@societe.ma'),
(11, 'Kacimi',    'Mounir',   2, 'Responsable commercial', '2019-07-22', 'm.kacimi@societe.ma'),
(12, 'Lazrak',    'Ikram',    1, 'Comptable',              '2023-09-11', 'i.lazrak@societe.ma'),
(13, 'Mouline',   'Said',     3, 'Developpeur',            '2020-12-01', 's.mouline@societe.ma'),
(14, 'Nejjar',    'Wafa',     5, 'Directrice financiere',  '2016-02-29', 'w.nejjar@societe.ma'),
(15, 'Ouahbi',    'Jamal',    2, 'Commercial',             '2024-06-17', 'j.ouahbi@societe.ma'),
(16, 'Rhazi',     'Karima',   4, 'Responsable RH',         '2018-04-14', 'k.rhazi@societe.ma'),
(17, 'Sefrioui',  'Badr',     3, 'Developpeur',            '2023-11-06', 'b.sefrioui@societe.ma'),
(18, 'Tazi',      'Naima',    1, 'Comptable',              '2022-03-28', 'n.tazi@societe.ma'),
(19, 'Yacoubi',   'Hamid',    2, 'Commercial',             '2021-01-18', 'h.yacoubi@societe.ma'),
(20, 'Zniber',    'Sara',     5, 'Directrice generale',    '2015-09-01', 's.zniber@societe.ma');

-- ---------------------------------------------------------------------
--  Incidents signalés
-- ---------------------------------------------------------------------

INSERT INTO Incident (NumIncident, DateIncident, TypeIncident, Description) VALUES
(101, '2026-04-03', 'Materiel',    'Panne du serveur d impression au deuxieme etage.'),
(102, '2026-04-08', 'Phishing',    'Tentative de hameconnage signalee par plusieurs employes. Aucune suite.'),
(103, '2026-04-14', 'Fuite',       'Copie non autorisee du fichier clients_strategiques.xlsx. La copie a eu lieu apres 20h00, en dehors des heures de bureau.'),
(104, '2026-04-14', 'Materiel',    'Coupure electrique brieve au premier etage.'),
(105, '2026-04-22', 'Fuite',       'Fausse alerte : le fichier signale etait un document public.'),
(106, '2026-04-29', 'Acces',       'Badge perdu declare par un employe du service Commercial.');

-- ---------------------------------------------------------------------
--  Badges
-- ---------------------------------------------------------------------

INSERT INTO Badge (NumBadge, NumEmploye, Actif) VALUES
('BDG-001',  1, 'oui'),
('BDG-002',  2, 'oui'),
('BDG-003',  3, 'oui'),
('BDG-004',  4, 'oui'),
('BDG-005',  5, 'oui'),
('BDG-006',  6, 'oui'),
('BDG-007',  7, 'oui'),
('BDG-008',  8, 'oui'),
('BDG-009',  9, 'oui'),
('BDG-010', 10, 'oui'),
('BDG-011', 11, 'oui'),
('BDG-012', 12, 'oui'),
('BDG-013', 13, 'oui'),
('BDG-014', 14, 'oui'),
('BDG-015', 15, 'oui'),
('BDG-016', 16, 'oui'),
('BDG-017', 17, 'oui'),
('BDG-018', 18, 'oui'),
('BDG-019', 19, 'oui'),
('BDG-020', 20, 'oui');

-- ---------------------------------------------------------------------
--  Accès au bâtiment le soir du 14 avril
--  (seuls ceux presents apres 20h00 sont pertinents)
-- ---------------------------------------------------------------------

INSERT INTO AccesBatiment (NumAcces, NumBadge, DateAcces, HeureAcces, Porte) VALUES
(201, 'BDG-002', '2026-04-14', '18:12', 'Entree principale'),
(202, 'BDG-003', '2026-04-14', '19:05', 'Entree principale'),
(203, 'BDG-013', '2026-04-14', '20:18', 'Entree principale'),
(204, 'BDG-007', '2026-04-14', '20:34', 'Entree secondaire'),
(205, 'BDG-017', '2026-04-14', '20:47', 'Entree principale'),
(206, 'BDG-009', '2026-04-14', '21:02', 'Entree secondaire'),
(207, 'BDG-011', '2026-04-14', '17:45', 'Entree principale'),
(208, 'BDG-018', '2026-04-14', '18:50', 'Entree principale'),
(209, 'BDG-005', '2026-04-14', '19:30', 'Entree principale'),
(210, 'BDG-001', '2026-04-13', '20:55', 'Entree principale'),
(211, 'BDG-015', '2026-04-13', '21:10', 'Entree secondaire'),
(212, 'BDG-013', '2026-04-15', '20:22', 'Entree principale'),
(213, 'BDG-004', '2026-04-14', '17:20', 'Entree principale'),
(214, 'BDG-010', '2026-04-14', '18:05', 'Entree principale'),
(215, 'BDG-016', '2026-04-14', '19:48', 'Entree principale');

-- ---------------------------------------------------------------------
--  Connexions VPN
-- ---------------------------------------------------------------------

INSERT INTO ConnexionVPN (NumConnexion, NumEmploye, DateConnexion, HeureConnexion, AdresseIP) VALUES
(301,  5, '2026-04-14', '19:35', '192.168.1.45'),
(302, 13, '2026-04-14', '20:25', '192.168.1.88'),
(303, 17, '2026-04-14', '20:52', '192.168.1.62'),
(304,  9, '2026-04-14', '21:08', '192.168.1.71'),
(305,  1, '2026-04-13', '21:00', '192.168.1.12'),
(306,  7, '2026-04-14', '20:40', '192.168.1.33'),
(307, 13, '2026-04-15', '20:30', '192.168.1.88'),
(308,  3, '2026-04-14', '19:10', '192.168.1.27'),
(309, 11, '2026-04-12', '20:15', '192.168.1.54'),
(310, 15, '2026-04-13', '21:20', '192.168.1.96');

-- ---------------------------------------------------------------------
--  Journal d'accès aux fichiers
-- ---------------------------------------------------------------------

INSERT INTO AccesFichier (NumJournal, NumEmploye, NomFichier, DateAcces, HeureAcces, Action) VALUES
(401,  2, 'bilan_2025.xlsx',              '2026-04-14', '18:20', 'Lecture'),
(402,  3, 'clients_strategiques.xlsx',    '2026-04-14', '19:12', 'Lecture'),
(403, 13, 'clients_strategiques.xlsx',    '2026-04-14', '20:31', 'Lecture'),
(404, 17, 'clients_strategiques.xlsx',    '2026-04-14', '21:05', 'Copie'),
(405,  9, 'config_reseau.txt',            '2026-04-14', '21:15', 'Lecture'),
(406,  5, 'documentation_api.pdf',        '2026-04-14', '19:40', 'Lecture'),
(407,  7, 'clients_strategiques.xlsx',    '2026-04-14', '20:45', 'Lecture'),
(408, 17, 'documentation_api.pdf',        '2026-04-10', '14:22', 'Lecture'),
(409, 13, 'clients_strategiques.xlsx',    '2026-04-15', '20:35', 'Lecture'),
(410,  1, 'clients_strategiques.xlsx',    '2026-04-13', '21:05', 'Copie'),
(411, 11, 'previsions_ventes.xlsx',       '2026-04-14', '17:50', 'Lecture'),
(412, 18, 'bilan_2025.xlsx',              '2026-04-14', '18:55', 'Lecture'),
(413, 17, 'clients_strategiques.xlsx',    '2026-04-14', '20:58', 'Lecture'),
(414, 15, 'clients_strategiques.xlsx',    '2026-04-13', '21:25', 'Lecture');

-- ---------------------------------------------------------------------
--  Courriers électroniques sortants
-- ---------------------------------------------------------------------

INSERT INTO EmailSortant (NumEmail, NumEmploye, Destinataire, DateEnvoi, HeureEnvoi, TailleMo) VALUES
(501,  2, 'comptable.externe@cabinet.ma',   '2026-04-14', '18:40',  1.20),
(502, 13, 'said.mouline@webmail.ma',        '2026-04-14', '20:50',  0.05),
(503, 17, 'contact@groupe-rival.ma',        '2026-04-14', '21:18', 14.60),
(504,  9, 'support@fournisseur.ma',         '2026-04-14', '21:30',  0.80),
(505,  3, 'client.pro@entreprise.ma',       '2026-04-14', '19:25',  2.10),
(506,  7, 'anas.guerraoui@webmail.ma',      '2026-04-14', '20:55',  0.30),
(507,  1, 'admin@prestataire-it.ma',        '2026-04-13', '21:20',  5.40),
(508, 17, 'badr.sefrioui@webmail.ma',       '2026-04-11', '10:15',  0.10),
(509, 15, 'contact@groupe-rival.ma',        '2026-04-13', '21:40',  0.20),
(510, 11, 'direction@partenaire.ma',        '2026-04-12', '20:35',  3.70);

-- ---------------------------------------------------------------------
--  Vérification de vos réponses
--  Comparez le resultat de votre requete avec la valeur enregistree ici.
-- ---------------------------------------------------------------------

CREATE TABLE Verification (
    Etape        INT,
    Question     VARCHAR(120),
    ReponseCodee VARCHAR(64),
    PRIMARY KEY (Etape)
);

INSERT INTO Verification (Etape, Question, ReponseCodee) VALUES
(1, 'Numero de l incident concerne',                  SHA2('103', 256)),
(2, 'Nom du fichier copie',                           SHA2('clients_strategiques.xlsx', 256)),
(3, 'Nombre de personnes entrees apres 20h00',        SHA2('4', 256)),
(4, 'Nom de l employe qui a copie le fichier',        SHA2('Sefrioui', 256)),
(5, 'Adresse du destinataire suspect',                SHA2('contact@groupe-rival.ma', 256)),
(6, 'Nom du complice interne',                        SHA2('Ouahbi', 256));

-- ---------------------------------------------------------------------
--  Verification du chargement
-- ---------------------------------------------------------------------

SELECT 'Service'       AS TableName, COUNT(*) AS NbLignes FROM Service
UNION ALL SELECT 'Employe',       COUNT(*) FROM Employe
UNION ALL SELECT 'Incident',      COUNT(*) FROM Incident
UNION ALL SELECT 'Badge',         COUNT(*) FROM Badge
UNION ALL SELECT 'AccesBatiment', COUNT(*) FROM AccesBatiment
UNION ALL SELECT 'ConnexionVPN',  COUNT(*) FROM ConnexionVPN
UNION ALL SELECT 'AccesFichier',  COUNT(*) FROM AccesFichier
UNION ALL SELECT 'EmailSortant',  COUNT(*) FROM EmailSortant;
