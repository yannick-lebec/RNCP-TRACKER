-- RNCP-TRACKER init (MVP)
-- Drops (dev only)
DROP TABLE IF EXISTS evidences;
DROP TABLE IF EXISTS user_skill_progress;
DROP TABLE IF EXISTS skills;
DROP TABLE IF EXISTS blocks;
DROP TABLE IF EXISTS tracks;
DROP TABLE IF EXISTS users;

-- Core catalog
CREATE TABLE users (
  id SERIAL PRIMARY KEY,
  email TEXT UNIQUE NOT NULL,
  display_name TEXT NOT NULL,
  created_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE TABLE tracks (
  id SERIAL PRIMARY KEY,
  slug TEXT UNIQUE NOT NULL,
  title TEXT NOT NULL,
  level TEXT NOT NULL,
  description TEXT,
  created_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE TABLE blocks (
  id SERIAL PRIMARY KEY,
  track_id INT NOT NULL REFERENCES tracks(id) ON DELETE CASCADE,
  code TEXT NOT NULL,              -- ex: "BC01"
  title TEXT NOT NULL,
  description TEXT,
  position INT NOT NULL DEFAULT 0, -- ordre d’affichage
  created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  UNIQUE(track_id, code)
);

CREATE TABLE skills (
  id SERIAL PRIMARY KEY,
  block_id INT NOT NULL REFERENCES blocks(id) ON DELETE CASCADE,
  code TEXT NOT NULL,              -- ex: "BC01-S01"
  title TEXT NOT NULL,
  description TEXT,
  position INT NOT NULL DEFAULT 0,
  created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  UNIQUE(block_id, code)
);

-- User progress
CREATE TYPE skill_status AS ENUM ('todo', 'in_progress', 'acquired');

CREATE TABLE user_skill_progress (
  user_id INT NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  skill_id INT NOT NULL REFERENCES skills(id) ON DELETE CASCADE,
  status skill_status NOT NULL DEFAULT 'todo',
  last_updated_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  notes TEXT,
  PRIMARY KEY (user_id, skill_id)
);

CREATE TABLE evidences (
  id SERIAL PRIMARY KEY,
  user_id INT NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  skill_id INT NOT NULL REFERENCES skills(id) ON DELETE CASCADE,
  title TEXT NOT NULL,
  url TEXT,             -- lien github / notion / drive
  comment TEXT,
  created_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

-- Seed: 1 user + 1 track RNCP6-like + blocks + skills
INSERT INTO users (email, display_name)
VALUES ('demo@rncp-tracker.local', 'Démo');

INSERT INTO tracks (slug, title, level, description)
VALUES (
  'rncp6-dev-web',
  'Parcours RNCP6 - Développeur Web',
  'RNCP6',
  'Suivi de progression basé sur les blocs de compétences attendus pour un niveau RNCP6.'
);

-- Blocks
INSERT INTO blocks (track_id, code, title, description, position)
SELECT t.id, b.code, b.title, b.description, b.position
FROM tracks t
JOIN (VALUES
  ('BC01', 'Concevoir et développer une interface utilisateur', 'Maquetter, intégrer, rendre accessible et dynamique.', 1),
  ('BC02', 'Concevoir et développer des composants métier (API)', 'Modéliser, exposer des services, tester et sécuriser.', 2),
  ('BC03', 'Persister et exploiter les données', 'Concevoir le schéma, requêter, garantir l’intégrité.', 3),
  ('BC04', 'Déployer et maintenir une application', 'CI/CD, monitoring, qualité et documentation.', 4)
) AS b(code, title, description, position) ON TRUE
WHERE t.slug = 'rncp6-dev-web';

-- Skills (exemples suffisamment complets pour démarrer)
-- BC01
INSERT INTO skills (block_id, code, title, description, position)
SELECT bl.id, s.code, s.title, s.description, s.position
FROM blocks bl
JOIN (VALUES
  ('BC01-S01','Réaliser une maquette et un parcours utilisateur','User stories, wireframes, validation du besoin.', 1),
  ('BC01-S02','Intégrer une interface responsive et accessible','HTML/CSS, RWD, a11y, bonnes pratiques.', 2),
  ('BC01-S03','Développer une UI dynamique','React, état, routing, formulaires, appels API.', 3)
) AS s(code, title, description, position) ON TRUE
WHERE bl.code = 'BC01';

-- BC02
INSERT INTO skills (block_id, code, title, description, position)
SELECT bl.id, s.code, s.title, s.description, s.position
FROM blocks bl
JOIN (VALUES
  ('BC02-S01','Concevoir une API REST','Routes, contrôleurs, validation, conventions.', 1),
  ('BC02-S02','Gérer l’authentification et l’autorisation','JWT/sessions, rôles, bonnes pratiques.', 2),
  ('BC02-S03','Tester et documenter l’API','Tests (unitaires/intégration), OpenAPI/Swagger.', 3)
) AS s(code, title, description, position) ON TRUE
WHERE bl.code = 'BC02';

-- BC03
INSERT INTO skills (block_id, code, title, description, position)
SELECT bl.id, s.code, s.title, s.description, s.position
FROM blocks bl
JOIN (VALUES
  ('BC03-S01','Concevoir un schéma relationnel','Tables, relations, contraintes, normalisation.', 1),
  ('BC03-S02','Écrire des requêtes SQL utiles','JOIN, agrégations, index, perf basique.', 2),
  ('BC03-S03','Mettre en place migrations et seed','Évolution du schéma, données de démo.', 3)
) AS s(code, title, description, position) ON TRUE
WHERE bl.code = 'BC03';

-- BC04
INSERT INTO skills (block_id, code, title, description, position)
SELECT bl.id, s.code, s.title, s.description, s.position
FROM blocks bl
JOIN (VALUES
  ('BC04-S01','Dockeriser l’application','Dockerfile, compose, variables d’env.', 1),
  ('BC04-S02','Mettre en place un pipeline CI','Lint/tests/build sur PR.', 2),
  ('BC04-S03','Déployer et monitorer','Logs, monitoring minimal, rollback.', 3)
) AS s(code, title, description, position) ON TRUE
WHERE bl.code = 'BC04';