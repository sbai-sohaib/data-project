-- ============================================================================
-- 01_schema.sql : Planification des examens et soutenances (PFE, Master, Doc)
-- Base de données Oracle (FreeSQL)
-- ============================================================================

-- 1. Table des filières et cycles de l'école
CREATE TABLE filieres (
    filiere_id   NUMBER(4)     CONSTRAINT pk_filieres PRIMARY KEY,
    nom_filiere  VARCHAR2(80)  CONSTRAINT nn_filiere_nom NOT NULL
                               CONSTRAINT uq_filiere_nom UNIQUE,
    cycle        VARCHAR2(20)  CONSTRAINT nn_filiere_cycle NOT NULL
                               CONSTRAINT ck_filiere_cycle CHECK (cycle IN ('INGENIEUR', 'MASTER', 'DOCTORAT')),
    nb_etudiants NUMBER(4)     CONSTRAINT nn_filiere_nb NOT NULL
                               CONSTRAINT ck_filiere_nb CHECK (nb_etudiants > 0)
);

-- 2. Table des salles (amphis, salles de TD, salles de soutenance)
CREATE TABLE salles (
    salle_id      NUMBER(4)    CONSTRAINT pk_salles PRIMARY KEY,
    code_salle    VARCHAR2(20) CONSTRAINT nn_salle_code NOT NULL
                               CONSTRAINT uq_salle_code UNIQUE,
    type_salle    VARCHAR2(20) CONSTRAINT nn_salle_type NOT NULL
                               CONSTRAINT ck_salle_type CHECK (type_salle IN ('AMPHI', 'SALLE_TD', 'SALLE_SOUTENANCE')),
    capacite_exam NUMBER(4)    CONSTRAINT nn_salle_cap NOT NULL
                               CONSTRAINT ck_salle_cap CHECK (capacite_exam > 0)
);

-- 3. Table des professeurs (surveillants et membres de jury)
CREATE TABLE professeurs (
    prof_id     NUMBER(4)     CONSTRAINT pk_professeurs PRIMARY KEY,
    nom_complet VARCHAR2(100) CONSTRAINT nn_prof_nom NOT NULL,
    departement VARCHAR2(60)  CONSTRAINT nn_prof_dept NOT NULL,
    grade       VARCHAR2(20)  CONSTRAINT nn_prof_grade NOT NULL
                              CONSTRAINT ck_prof_grade CHECK (grade IN ('PA', 'PH', 'PES')),
    email       VARCHAR2(100) CONSTRAINT nn_prof_email NOT NULL
                              CONSTRAINT uq_prof_email UNIQUE
);

-- 4. Table des modules enseignés par filière
CREATE TABLE modules (
    module_id           NUMBER(4)     CONSTRAINT pk_modules PRIMARY KEY,
    nom_module          VARCHAR2(100) CONSTRAINT nn_module_nom NOT NULL,
    filiere_id          NUMBER(4)     CONSTRAINT nn_module_filiere NOT NULL
                                      CONSTRAINT fk_module_filiere REFERENCES filieres(filiere_id),
    prof_responsable_id NUMBER(4)     CONSTRAINT fk_module_prof REFERENCES professeurs(prof_id)
);

-- 5. Table des épreuves (examens écrits + soutenances PFE, Master, Doctorat)
-- Note : module_id peut être NULL (ex: thèse), salle_id et date_epreuve peuvent être NULL (non encore planifié)
CREATE TABLE epreuves (
    epreuve_id   NUMBER(4)     CONSTRAINT pk_epreuves PRIMARY KEY,
    titre        VARCHAR2(120) CONSTRAINT nn_epreuve_titre NOT NULL,
    type_epreuve VARCHAR2(25)  CONSTRAINT nn_epreuve_type NOT NULL
                               CONSTRAINT ck_epreuve_type CHECK (
                                   type_epreuve IN ('EXAMEN_ECRIT', 'SOUTENANCE_PFE', 'SOUTENANCE_MASTER', 'THESE_DOCTORAT')
                               ),
    module_id    NUMBER(4)     CONSTRAINT fk_epreuve_module REFERENCES modules(module_id),
    salle_id     NUMBER(4)     CONSTRAINT fk_epreuve_salle REFERENCES salles(salle_id),
    date_epreuve DATE,
    creneau      VARCHAR2(20)  CONSTRAINT ck_epreuve_creneau CHECK (
                                   creneau IN ('08:30-10:30', '10:45-12:45', '14:30-16:30', '16:45-18:45')
                               ),
    nb_inscrits  NUMBER(4)     CONSTRAINT nn_epreuve_inscrits NOT NULL
                               CONSTRAINT ck_epreuve_inscrits CHECK (nb_inscrits > 0)
);

-- 6. Table d'affectation des professeurs (surveillance ou jury)
CREATE TABLE affectations_profs (
    affectation_id NUMBER(5)     CONSTRAINT pk_affectations PRIMARY KEY,
    epreuve_id     NUMBER(4)     CONSTRAINT nn_aff_epreuve NOT NULL
                                 CONSTRAINT fk_aff_epreuve REFERENCES epreuves(epreuve_id),
    prof_id        NUMBER(4)     CONSTRAINT nn_aff_prof NOT NULL
                                 CONSTRAINT fk_aff_prof REFERENCES professeurs(prof_id),
    role           VARCHAR2(20)  CONSTRAINT nn_aff_role NOT NULL
                                 CONSTRAINT ck_aff_role CHECK (
                                     role IN ('SURVEILLANT', 'PRESIDENT_JURY', 'RAPPORTEUR', 'ENCADRANT')
                                 ),
    remarque       VARCHAR2(150),
    CONSTRAINT uq_aff_epreuve_prof UNIQUE (epreuve_id, prof_id)
);
