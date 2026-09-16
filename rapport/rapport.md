# Projet de synthèse : fuite de données

**Auteure :** Fatima Zahra Bayouni  
**Date :** 16 septembre 2026

## 1. Contexte et objectif

Une entreprise a constaté qu'un fichier confidentiel avait été copié puis envoyé à l'extérieur. Les journaux disponibles sont regroupés dans la base MySQL `fuitedonnees` : accès au bâtiment, connexions VPN, accès aux fichiers et courriers sortants. L'objectif est de suivre les six étapes de l'énoncé pour identifier l'incident, le fichier concerné, les personnes présentes le soir de la copie, l'auteur de la copie, le destinataire du courriel et un éventuel complice interne.

Le fichier `fuite_donnees.sql` crée la base et charge toutes les données de l'enquête. Il contient aussi une table `Verification` qui stocke les réponses attendues sous forme de hash SHA2. Les requêtes de ce rapport sont écrites pour MySQL à partir des tables `Incident`, `Employe`, `Service`, `Badge`, `AccesBatiment`, `AccesFichier` et `EmailSortant`.

## 2. Étape 1 : identifier l'incident

La table `Incident` contient deux lignes de type `Fuite`. La première décrit une copie non autorisée du fichier `clients_strategiques.xlsx` après 20 h 00. La seconde correspond à une fausse alerte. La requête suivante permet de comparer les deux descriptions :

```sql
SELECT NumIncident, DateIncident, Description
FROM Incident
WHERE TypeIncident = 'Fuite';
```

L'incident retenu est le numéro **103**, daté du **14 avril 2026**. La copie a eu lieu après 20 h 00 et le fichier concerné est `clients_strategiques.xlsx`.

## 3. Étape 2 : retrouver les accès au fichier

Pour connaître les personnes qui ont consulté ou copié le fichier ce jour-là, il faut joindre le journal des fichiers à la table des employés :

```sql
SELECT e.Nom, e.Prenom, a.HeureAcces, a.Action
FROM AccesFichier AS a
JOIN Employe AS e ON e.NumEmploye = a.NumEmploye
WHERE a.NomFichier = 'clients_strategiques.xlsx'
  AND a.DateAcces = '2026-04-14'
ORDER BY a.HeureAcces;
```

Les accès du 14 avril 2026 sont les suivants :

| Employé | Heure | Action |
|---|---:|---|
| Chraibi Omar | 19:12 | Lecture |
| Mouline Said | 20:31 | Lecture |
| Guerraoui Anas | 20:45 | Lecture |
| Sefrioui Badr | 20:58 | Lecture |
| Sefrioui Badr | 21:05 | Copie |

Une seule copie apparaît dans cette liste, à 21 h 05. Le nom exact du fichier copié est donc **`clients_strategiques.xlsx`**.

## 4. Étape 3 : lister les personnes présentes après 20 h 00

Les entrées dans le bâtiment sont enregistrées dans `AccesBatiment`. Le badge permet de retrouver l'employé correspondant. Les heures étant stockées au format texte `HH:MM`, une comparaison directe avec `'20:00'` fonctionne pour ce jeu de données :

```sql
SELECT e.Nom, e.Prenom, b.HeureAcces, b.Porte
FROM AccesBatiment AS b
JOIN Badge AS bg ON bg.NumBadge = b.NumBadge
JOIN Employe AS e ON e.NumEmploye = bg.NumEmploye
WHERE b.DateAcces = '2026-04-14'
  AND b.HeureAcces > '20:00'
ORDER BY b.HeureAcces;
```

Le 14 avril 2026, **4 personnes** sont entrées après 20 h 00 :

| Employé | Heure | Porte |
|---|---:|---|
| Mouline Said | 20:18 | Entrée principale |
| Guerraoui Anas | 20:34 | Entrée secondaire |
| Sefrioui Badr | 20:47 | Entrée principale |
| Ismaili Rachid | 21:02 | Entrée secondaire |

## 5. Étape 4 : identifier l'auteur de la copie

La copie a eu lieu le 14 avril à 21 h 05. Il faut vérifier que son auteur fait partie des personnes entrées après 20 h 00 le même jour :

```sql
SELECT e.Nom, e.Prenom, s.NomService, a.HeureAcces
FROM AccesFichier AS a
JOIN Employe AS e ON e.NumEmploye = a.NumEmploye
JOIN Service AS s ON s.NumService = e.NumService
WHERE a.NomFichier = 'clients_strategiques.xlsx'
  AND a.DateAcces = '2026-04-14'
  AND a.Action = 'Copie'
  AND EXISTS (
      SELECT 1
      FROM AccesBatiment AS b
      JOIN Badge AS bg ON bg.NumBadge = b.NumBadge
      WHERE bg.NumEmploye = e.NumEmploye
        AND b.DateAcces = a.DateAcces
        AND b.HeureAcces > '20:00'
  );
```

Le résultat est **Sefrioui Badr**, du service **Informatique**, avec une copie à **21 h 05**. Le journal contient aussi une copie du même fichier par Amrani Khalil le 13 avril à 21 h 05, mais elle ne correspond ni à la date ni à la personne recherchée.

## 6. Étape 5 : retrouver le destinataire du courriel

Les courriers sortants de Sefrioui Badr le jour de l'incident sont obtenus avec la requête suivante :

```sql
SELECT em.Destinataire, em.HeureEnvoi, em.TailleMo
FROM EmailSortant AS em
JOIN Employe AS e ON e.NumEmploye = em.NumEmploye
WHERE e.NumEmploye = 17
  AND em.DateEnvoi = '2026-04-14'
ORDER BY em.HeureEnvoi;
```

Un seul message apparaît : il est envoyé à **21 h 18** à l'adresse **`contact@groupe-rival.ma`**. Sa taille est de **14,60 Mo**, ce qui est beaucoup plus élevé que les autres messages de la soirée et correspond à l'envoi d'une pièce jointe volumineuse. Cette adresse externe est donc le destinataire suspect.

## 7. Étape 6 : rechercher un complice interne

Pour savoir si une autre personne de l'entreprise a déjà écrit à cette adresse, on compare les destinataires des courriers sortants :

```sql
SELECT DISTINCT e.Nom, e.Prenom, s.NomService, em.DateEnvoi, em.HeureEnvoi
FROM EmailSortant AS em
JOIN Employe AS e ON e.NumEmploye = em.NumEmploye
JOIN Service AS s ON s.NumService = e.NumService
WHERE em.Destinataire = 'contact@groupe-rival.ma'
  AND em.NumEmploye <> 17
ORDER BY em.DateEnvoi, em.HeureEnvoi;
```

Le second expéditeur est **Ouahbi Jamal**, du service **Commercial**. Il avait envoyé un message à la même adresse le 13 avril 2026 à 21 h 40. Son service est différent de celui de Sefrioui Badr, ce qui confirme l'existence d'une complicité interne.

## 8. Synthèse de l'enquête

| Étape | Question | Réponse trouvée |
|---:|---|---|
| 1 | Numéro de l'incident concerné | 103 |
| 2 | Nom du fichier copié | `clients_strategiques.xlsx` |
| 3 | Nombre de personnes entrées après 20 h 00 | 4 |
| 4 | Employé ayant copié le fichier | Sefrioui Badr |
| 5 | Adresse du destinataire suspect | `contact@groupe-rival.ma` |
| 6 | Nom du complice interne | Ouahbi Jamal |

Les six réponses correspondent aux valeurs enregistrées dans la table `Verification` du script. La requête de contrôle peut être utilisée après chaque étape :

```sql
SELECT Etape, Question,
       CASE WHEN ReponseCodee = SHA2('Sefrioui', 256)
            THEN 'CORRECT' ELSE 'A REVOIR' END AS Resultat
FROM Verification
WHERE Etape = 4;
```

## 9. Conclusion

L'analyse des journaux montre que la copie du fichier `clients_strategiques.xlsx` a été effectuée par Badr Sefrioui, du service Informatique, le 14 avril 2026 à 21 h 05. Le fichier a ensuite été envoyé le même soir à 21 h 18 vers l'adresse externe `contact@groupe-rival.ma`. Un autre employé, Jamal Ouahbi du service Commercial, avait déjà contacté cette adresse la veille.

Le scénario met en évidence l'importance de croiser plusieurs sources de journaux et de vérifier systématiquement les dates et les heures. Une restriction des destinataires externes et une surveillance des copies de fichiers sensibles hors des heures de bureau auraient permis de détecter plus rapidement l'incident.
