USE bibliotheque;

-- =========================
-- ETAPE 2 : INSERT
-- =========================

-- Auteurs
INSERT INTO auteur (nom)
VALUES ('Victor Hugo'), ('George Orwell'), ('Jane Austen');

SELECT * FROM auteur;

-- Ouvrages (en récupérant l'id auteur via sous-requête)
INSERT INTO ouvrage (titre, disponible, auteur_id)
VALUES
  ('Les Misérables', TRUE,  (SELECT id FROM auteur WHERE nom='Victor Hugo'   LIMIT 1)),
  ('1984',           FALSE, (SELECT id FROM auteur WHERE nom='George Orwell' LIMIT 1)),
  ('Pride and Prejudice', TRUE, (SELECT id FROM auteur WHERE nom='Jane Austen' LIMIT 1));

SELECT * FROM ouvrage;

-- Abonnés
INSERT INTO abonne (nom, email)
VALUES ('Karim', 'karim@mail.com'),
       ('Lucie', 'lucie@mail.com');

SELECT * FROM abonne;

-- Emprunt (ex: Karim emprunte '1984')
INSERT INTO emprunt (ouvrage_id, abonne_id, date_debut)
VALUES (
  (SELECT id FROM ouvrage WHERE titre='1984' LIMIT 1),
  (SELECT id FROM abonne WHERE nom='Karim' LIMIT 1),
  '2025-06-18'
);

SELECT * FROM emprunt;

-- =========================
-- ETAPE 3 : UPDATE
-- =========================

-- Marquer un ouvrage comme indisponible
UPDATE ouvrage
SET disponible = FALSE
WHERE titre = 'Les Misérables';

SELECT * FROM ouvrage WHERE titre='Les Misérables';

-- Mettre à jour l’email d’un abonné
UPDATE abonne
SET email = 'karim.new@mail.com'
WHERE nom = 'Karim';

SELECT * FROM abonne WHERE nom='Karim';

-- Clôturer un emprunt (sur clé primaire composite)
UPDATE emprunt
SET date_fin = CURDATE()
WHERE ouvrage_id = (SELECT id FROM ouvrage WHERE titre='1984' LIMIT 1)
  AND abonne_id  = (SELECT id FROM abonne WHERE nom='Karim' LIMIT 1)
  AND date_debut = '2025-06-18';

SELECT * FROM emprunt;

-- =========================
-- ETAPE 4 : DELETE
-- =========================

-- Supprimer un auteur -> supprime ses ouvrages (CASCADE)
DELETE FROM auteur
WHERE nom = 'George Orwell';

-- Vérifier
SELECT * FROM auteur;
SELECT * FROM ouvrage;

-- Tenter de supprimer un ouvrage emprunté (RESTRICT) :
-- (si un emprunt existe encore et référence l’ouvrage, la suppression doit échouer)
DELETE FROM ouvrage
WHERE titre = '1984';

-- Supprimer un abonné (CASCADE sur emprunt)
DELETE FROM abonne
WHERE nom = 'Lucie';

SELECT * FROM abonne;
SELECT * FROM emprunt;

-- =========================
-- ETAPE 5 : TRANSACTION (exemple simple)
-- =========================

START TRANSACTION;

INSERT INTO abonne (nom, email)
VALUES ('Samir', 'samir@mail.com');

INSERT INTO emprunt (ouvrage_id, abonne_id, date_debut)
VALUES (
  (SELECT id FROM ouvrage WHERE titre='Pride and Prejudice' LIMIT 1),
  LAST_INSERT_ID(),
  '2025-06-19'
);

-- Valider :
COMMIT;

-- En cas de test d'annulation, remplace COMMIT par :
-- ROLLBACK;

SELECT * FROM abonne WHERE nom='Samir';
SELECT * FROM emprunt;
