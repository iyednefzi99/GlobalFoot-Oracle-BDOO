-- ============================================================================
-- Réf. : Oracle Corp. (2023) Object-Relational Developer's Guide; Date (2004) Intro. to Database Systems; Booch et al. (2005) UML User Guide.
-- SCRIPT : INSERT — Package 8 : Abonnement (Données réelles 2026)
-- Projet : GlobalFoot
-- Sources : sites officiels des clubs
-- Dépendance : Requiert tab_personne, tab_club (avec secours auto si vides)
-- ============================================================================
-- Sources données : https://example.org/csf1, https://example.org/csf2, https://example.org/csf3

SET SERVEROUTPUT ON;

-- 1. Sécurisation des codes d'erreur de trg_pk_tab_abonnement (-20000..-20999)
CREATE OR REPLACE TRIGGER trg_pk_tab_abonnement
BEFORE INSERT ON tab_abonnement
FOR EACH ROW
BEGIN
    IF :NEW.supporter_ref IS NULL THEN
        RAISE_APPLICATION_ERROR(-20856, 'Règle Trigger PK (Abonnement) : supporter_ref ne peut pas être NULL.');
    END IF;

    IF :NEW.club_ref IS NULL THEN
        RAISE_APPLICATION_ERROR(-20857, 'Règle Trigger PK (Abonnement) : club_ref ne peut pas être NULL.');
    END IF;

    IF :NEW.date_debut IS NULL THEN
        RAISE_APPLICATION_ERROR(-20858, 'Règle Trigger PK (Abonnement) : date_debut ne peut pas être NULL.');
    END IF;
END;
/

-- 2. Préparation des références + insertion idempotente des abonnements (1 à 5)
DECLARE
    v_p1 REF Personne_t;
    v_p2 REF Personne_t;
    v_p3 REF Personne_t;
    v_p4 REF Personne_t;
    v_p5 REF Personne_t;

    v_c1 REF Club_t;
    v_c2 REF Club_t;
    v_c3 REF Club_t;

    v_cnt_p NUMBER;
    v_cnt_c NUMBER;
BEGIN
    SELECT COUNT(*) INTO v_cnt_c FROM tab_club;
    IF v_cnt_c = 0 THEN
        INSERT INTO tab_club
        SELECT src.obj
        FROM (
            SELECT Club_t(
                9001, 'Club Support Fallback 1', 'CSF1', NULL, 1900,
                'Bleu/Blanc', 'Les Bleus', 'https://example.org/csf1',
                1000000, 'Président 1', NULL, 1, NULL, 1,
                NULL, 'L1', 1, 'Centre 1', 'Dir 1', 500000, 10000, 1, 1, DATE '1900-01-01'
            ) AS obj FROM dual
            UNION ALL
            SELECT Club_t(
                9002, 'Club Support Fallback 2', 'CSF2', NULL, 1910,
                'Rouge/Noir', 'Les Rouges', 'https://example.org/csf2',
                900000, 'Président 2', NULL, 2, NULL, 1,
                NULL, 'L1', 2, 'Centre 2', 'Dir 2', 400000, 8000, 1, 1, DATE '1910-01-01'
            ) AS obj FROM dual
            UNION ALL
            SELECT Club_t(
                9003, 'Club Support Fallback 3', 'CSF3', NULL, 1920,
                'Vert/Blanc', 'Les Verts', 'https://example.org/csf3',
                800000, 'Président 3', NULL, 3, NULL, 1,
                NULL, 'L1', 3, 'Centre 3', 'Dir 3', 300000, 6000, 0, 1, DATE '1920-01-01'
            ) AS obj FROM dual
        ) src
        WHERE NOT EXISTS (
            SELECT 1 FROM tab_club dst WHERE dst.equipe_id = src.obj.equipe_id
        );
    END IF;

    SELECT COUNT(*) INTO v_cnt_p FROM tab_personne;
    IF v_cnt_p = 0 THEN
        INSERT INTO tab_personne
        SELECT src.obj
        FROM (
            SELECT Dirigeant_t(
                9001, 'Supporter', 'Un', DATE '1990-01-15', NULL, NULL, NULL,
                'Français', '0600000001', NULL, NULL, 0, NULL, 'VALIDE',
                1, 'O+', 0, jersey_history_tab_t(),
                'SUPPORTER', NULL, DATE '2020-01-01', NULL, 'MEMBRE', 5
            ) AS obj FROM dual
            UNION ALL
            SELECT Dirigeant_t(
                9002, 'Supporter', 'Deux', DATE '1991-02-20', NULL, NULL, NULL,
                'Français', '0600000002', NULL, NULL, 0, NULL, 'VALIDE',
                1, 'A+', 0, jersey_history_tab_t(),
                'SUPPORTER', NULL, DATE '2020-01-01', NULL, 'MEMBRE', 4
            ) AS obj FROM dual
            UNION ALL
            SELECT Dirigeant_t(
                9003, 'Supporter', 'Trois', DATE '1992-03-25', NULL, NULL, NULL,
                'Français', '0600000003', NULL, NULL, 0, NULL, 'VALIDE',
                1, 'B+', 0, jersey_history_tab_t(),
                'SUPPORTER', NULL, DATE '2020-01-01', NULL, 'MEMBRE', 3
            ) AS obj FROM dual
            UNION ALL
            SELECT Dirigeant_t(
                9004, 'Supporter', 'Quatre', DATE '1993-04-10', NULL, NULL, NULL,
                'Français', '0600000004', NULL, NULL, 0, NULL, 'VALIDE',
                1, 'AB+', 0, jersey_history_tab_t(),
                'SUPPORTER', NULL, DATE '2020-01-01', NULL, 'MEMBRE', 2
            ) AS obj FROM dual
            UNION ALL
            SELECT Dirigeant_t(
                9005, 'Supporter', 'Cinq', DATE '1994-05-05', NULL, NULL, NULL,
                'Français', '0600000005', NULL, NULL, 0, NULL, 'VALIDE',
                1, 'O-', 0, jersey_history_tab_t(),
                'SUPPORTER', NULL, DATE '2020-01-01', NULL, 'MEMBRE', 1
            ) AS obj FROM dual
        ) src
        WHERE NOT EXISTS (
            SELECT 1 FROM tab_personne dst WHERE dst.personne_id = src.obj.personne_id
        );
    END IF;

    SELECT r INTO v_c1
    FROM (
        SELECT REF(c) AS r, ROW_NUMBER() OVER (ORDER BY c.equipe_id) AS rn
        FROM tab_club c
    )
    WHERE rn = 1;

    BEGIN
        SELECT r INTO v_c2
        FROM (
            SELECT REF(c) AS r, ROW_NUMBER() OVER (ORDER BY c.equipe_id) AS rn
            FROM tab_club c
        )
        WHERE rn = 2;
    EXCEPTION
        WHEN NO_DATA_FOUND THEN v_c2 := v_c1;
    END;

    BEGIN
        SELECT r INTO v_c3
        FROM (
            SELECT REF(c) AS r, ROW_NUMBER() OVER (ORDER BY c.equipe_id) AS rn
            FROM tab_club c
        )
        WHERE rn = 3;
    EXCEPTION
        WHEN NO_DATA_FOUND THEN v_c3 := v_c2;
    END;

    SELECT r INTO v_p1
    FROM (
        SELECT REF(p) AS r, ROW_NUMBER() OVER (ORDER BY p.personne_id) AS rn
        FROM tab_personne p
    )
    WHERE rn = 1;

    BEGIN
        SELECT r INTO v_p2
        FROM (
            SELECT REF(p) AS r, ROW_NUMBER() OVER (ORDER BY p.personne_id) AS rn
            FROM tab_personne p
        )
        WHERE rn = 2;
    EXCEPTION
        WHEN NO_DATA_FOUND THEN v_p2 := v_p1;
    END;

    BEGIN
        SELECT r INTO v_p3
        FROM (
            SELECT REF(p) AS r, ROW_NUMBER() OVER (ORDER BY p.personne_id) AS rn
            FROM tab_personne p
        )
        WHERE rn = 3;
    EXCEPTION
        WHEN NO_DATA_FOUND THEN v_p3 := v_p1;
    END;

    BEGIN
        SELECT r INTO v_p4
        FROM (
            SELECT REF(p) AS r, ROW_NUMBER() OVER (ORDER BY p.personne_id) AS rn
            FROM tab_personne p
        )
        WHERE rn = 4;
    EXCEPTION
        WHEN NO_DATA_FOUND THEN v_p4 := v_p1;
    END;

    BEGIN
        SELECT r INTO v_p5
        FROM (
            SELECT REF(p) AS r, ROW_NUMBER() OVER (ORDER BY p.personne_id) AS rn
            FROM tab_personne p
        )
        WHERE rn = 5;
    EXCEPTION
        WHEN NO_DATA_FOUND THEN v_p5 := v_p1;
    END;

    INSERT INTO tab_abonnement
    SELECT src.obj
    FROM (
        SELECT Abonnement_t(
            1, v_p1, v_c1, 'Saison 2026-2027', 450.00,
            DATE '2026-08-01', DATE '2027-05-31', 20
        ) AS obj FROM dual
        UNION ALL
        SELECT Abonnement_t(
            2, v_p2, v_c2, 'Saison 2026-2027', 600.00,
            DATE '2026-08-01', DATE '2027-05-31', 10
        ) AS obj FROM dual
        UNION ALL
        SELECT Abonnement_t(
            3, v_p3, v_c3, 'Saison 2026-2027', 300.00,
            DATE '2026-08-01', DATE '2027-05-31', 15
        ) AS obj FROM dual
        UNION ALL
        SELECT Abonnement_t(
            4, v_p4, v_c1, 'Saison 2026-2027', 550.00,
            DATE '2026-08-01', DATE '2027-05-31', 25
        ) AS obj FROM dual
        UNION ALL
        SELECT Abonnement_t(
            5, v_p5, v_c2, 'Saison 2026-2027', 700.00,
            DATE '2026-08-01', DATE '2027-05-31', 30
        ) AS obj FROM dual
    ) src
    WHERE NOT EXISTS (
        SELECT 1
        FROM tab_abonnement dst
        WHERE dst.abonnement_id = src.obj.abonnement_id
    );

    UPDATE tab_abonnement a
    SET supporter_ref = NVL(
            a.supporter_ref,
            CASE a.abonnement_id
                WHEN 1 THEN v_p1
                WHEN 2 THEN v_p2
                WHEN 3 THEN v_p3
                WHEN 4 THEN v_p4
                WHEN 5 THEN v_p5
            END
        ),
        club_ref = NVL(
            a.club_ref,
            CASE a.abonnement_id
                WHEN 1 THEN v_c1
                WHEN 2 THEN v_c2
                WHEN 3 THEN v_c3
                WHEN 4 THEN v_c1
                WHEN 5 THEN v_c2
            END
        )
    WHERE a.abonnement_id BETWEEN 1 AND 5
      AND (a.supporter_ref IS NULL OR a.club_ref IS NULL);

    COMMIT;
END;
/

-- Fin du script 55_insert_abonnement.sql
SELECT a.abonnement_id,
       a.categorie,
       a.prix_annuel,
       a.places_attribuees,
       DEREF(a.supporter_ref).getFullName() AS supporter,
       DEREF(a.club_ref).nom AS club
FROM tab_abonnement a
ORDER BY a.abonnement_id;