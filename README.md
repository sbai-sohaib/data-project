# Exam & Defense Scheduling Database (Engineering Schools)

## 1. The Problem
Scheduling written exams alongside PFE (Final Year Projects), Master, and PhD defenses is often managed through scattered spreadsheets. This manual process frequently leads to room overbooking, capacity overflows, professor double-bookings, and unscheduled defenses.

## 2. Who Has It
Academic coordinators, department heads, and exam committee administrators at engineering schools (such as INSEA or ENSIAS) who must organize rooms, time slots, proctors, and jury members across all academic cycles every semester.

## 3. Database Schema (ERD)

```mermaid
erDiagram
    FILIERES ||--o{ MODULES : "contains"
    PROFESSEURS ||--o{ MODULES : "leads"
    MODULES ||--o{ EPREUVES : "evaluated_by"
    SALLES ||--o{ EPREUVES : "hosts"
    EPREUVES ||--o{ AFFECTATIONS_PROFS : "requires"
    PROFESSEURS ||--o{ AFFECTATIONS_PROFS : "assigned_to"

    FILIERES {
        NUMBER filiere_id PK
        VARCHAR2 nom_filiere UK
        VARCHAR2 cycle
        NUMBER nb_etudiants
    }
    SALLES {
        NUMBER salle_id PK
        VARCHAR2 code_salle UK
        VARCHAR2 type_salle
        NUMBER capacite_exam
    }
    PROFESSEURS {
        NUMBER prof_id PK
        VARCHAR2 nom_complet
        VARCHAR2 departement
        VARCHAR2 grade
        VARCHAR2 email UK
    }
    MODULES {
        NUMBER module_id PK
        VARCHAR2 nom_module
        NUMBER filiere_id FK
        NUMBER prof_responsable_id FK
    }
    EPREUVES {
        NUMBER epreuve_id PK
        VARCHAR2 titre
        VARCHAR2 type_epreuve
        NUMBER module_id FK
        NUMBER salle_id FK
        DATE date_epreuve
        VARCHAR2 creneau
        NUMBER nb_inscrits
    }
    AFFECTATIONS_PROFS {
        NUMBER affectation_id PK
        NUMBER epreuve_id FK
        NUMBER prof_id FK
        VARCHAR2 role
        VARCHAR2 remarque
    }
```
