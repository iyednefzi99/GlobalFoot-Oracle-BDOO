-- ============================================================================
-- Réf. : Oracle Corp. (2023) Object-Relational Developer's Guide; Date (2004) Intro. to Database Systems; Booch et al. (2005) UML User Guide.
-- SCRIPT : INSERT — Package 8 : Droits Média (Données réelles 2026)
-- Projet : GlobalFoot
-- Sources : sportbusiness.com, sportspromedia.com
-- Dépendance : Requiert tab_competition (avec secours auto si vide)
-- ============================================================================

SET SERVEROUTPUT ON;

-- 1. Sécurisation des codes d'erreur de trg_pk_tab_droits_media (-20000..-20999)
CREATE OR REPLACE TRIGGER trg_pk_tab_droits_media
BEFORE INSERT ON tab_droits_media
FOR EACH ROW
BEGIN
    IF :NEW.diffuseur IS NULL THEN
        RAISE_APPLICATION_ERROR(-20865, 'Règle Trigger PK (Droits Média) : diffuseur ne peut pas être NULL.');
    END IF;

    IF :NEW.competition_ref IS NULL THEN
        RAISE_APPLICATION_ERROR(-20866, 'Règle Trigger PK (Droits Média) : competition_ref ne peut pas être NULL.');
    END IF;

    IF :NEW.date_debut IS NULL THEN
        RAISE_APPLICATION_ERROR(-20867, 'Règle Trigger PK (Droits Média) : date_debut ne peut pas être NULL.');
    END IF;
END;
/

-- 2. Résolution des compétitions + insertion idempotente des droits médias (1 à 5)
DECLARE
    v_comp1 REF Competition_t;
    v_comp2 REF Competition_t;
    v_comp3 REF Competition_t;
    v_comp4 REF Competition_t;
    v_comp5 REF Competition_t;

    v_cnt_c NUMBER;
BEGIN
    SELECT COUNT(*) INTO v_cnt_c FROM tab_competition;
    IF v_cnt_c = 0 THEN
        INSERT INTO tab_competition
        SELECT src.obj
        FROM (
            SELECT Championnat_t(
                9001, 'Compétition Média Fallback 1', '2026-2027', 'Championnat', 'MASCULIN',
                NULL, NULL, 'Format standard', 20, 2, 3, 4,
                'Sponsor 1', 100000000, 50000000, NULL, NULL, 1,
                DATE '2026-08-01', DATE '2027-05-31',
                'DIV1', 1, 3, 1, 0, 0, 0, 5, 5,
                DATE '2026-06-01', DATE '2026-08-31',
                DATE '2027-01-01', DATE '2027-01-31'
            ) AS obj FROM dual
        ) src
        WHERE NOT EXISTS (
            SELECT 1 FROM tab_competition dst WHERE dst.competition_id = src.obj.competition_id
        );
    END IF;

    SELECT r INTO v_comp1
    FROM (
        SELECT REF(c) AS r, ROW_NUMBER() OVER (ORDER BY c.competition_id) AS rn
        FROM tab_competition c
    )
    WHERE rn = 1;

    BEGIN
        SELECT r INTO v_comp2
        FROM (
            SELECT REF(c) AS r, ROW_NUMBER() OVER (ORDER BY c.competition_id) AS rn
            FROM tab_competition c
        )
        WHERE rn = 2;
    EXCEPTION
        WHEN NO_DATA_FOUND THEN v_comp2 := v_comp1;
    END;

    BEGIN
        SELECT r INTO v_comp3
        FROM (
            SELECT REF(c) AS r, ROW_NUMBER() OVER (ORDER BY c.competition_id) AS rn
            FROM tab_competition c
        )
        WHERE rn = 3;
    EXCEPTION
        WHEN NO_DATA_FOUND THEN v_comp3 := v_comp1;
    END;

    BEGIN
        SELECT r INTO v_comp4
        FROM (
            SELECT REF(c) AS r, ROW_NUMBER() OVER (ORDER BY c.competition_id) AS rn
            FROM tab_competition c
        )
        WHERE rn = 4;
    EXCEPTION
        WHEN NO_DATA_FOUND THEN v_comp4 := v_comp1;
    END;

    BEGIN
        SELECT r INTO v_comp5
        FROM (
            SELECT REF(c) AS r, ROW_NUMBER() OVER (ORDER BY c.competition_id) AS rn
            FROM tab_competition c
        )
        WHERE rn = 5;
    EXCEPTION
        WHEN NO_DATA_FOUND THEN v_comp5 := v_comp1;
    END;

    INSERT INTO tab_droits_media
    SELECT src.obj
    FROM (
        SELECT DroitsMedia_t(
            1, 'Canal+ Sport', v_comp1, 800000000,
            DATE '2024-07-01', DATE '2027-06-30', 'France, Belgique, Suisse',
            1, 'TV, Streaming, Mobile'
        ) AS obj FROM dual
        UNION ALL
        SELECT DroitsMedia_t(
            2, 'beIN Sports', v_comp2, 1500000000,
            DATE '2024-07-01', DATE '2027-06-30', 'France, Espagne, Italie',
            1, 'TV, Streaming, Mobile'
        ) AS obj FROM dual
        UNION ALL
        SELECT DroitsMedia_t(
            3, 'DAZN', v_comp3, 2000000000,
            DATE '2024-07-01', DATE '2027-06-30', 'Monde entier',
            0, 'Streaming, Mobile'
        ) AS obj FROM dual
        UNION ALL
        SELECT DroitsMedia_t(
            4, 'Sky Sports', v_comp4, 1200000000,
            DATE '2024-07-01', DATE '2027-06-30', 'Royaume-Uni, Irlande',
            1, 'TV, Streaming, Mobile'
        ) AS obj FROM dual
        UNION ALL
        SELECT DroitsMedia_t(
            5, 'Movistar+', v_comp5, 900000000,
            DATE '2024-07-01', DATE '2027-06-30', 'Espagne',
            1, 'TV, Streaming, Mobile'
        ) AS obj FROM dual
    ) src
    WHERE NOT EXISTS (
        SELECT 1
        FROM tab_droits_media dst
        WHERE dst.media_id = src.obj.media_id
    );

    UPDATE tab_droits_media d
    SET competition_ref = NVL(
            d.competition_ref,
            CASE d.media_id
                WHEN 1 THEN v_comp1
                WHEN 2 THEN v_comp2
                WHEN 3 THEN v_comp3
                WHEN 4 THEN v_comp4
                WHEN 5 THEN v_comp5
            END
        )
    WHERE d.media_id BETWEEN 1 AND 5
      AND d.competition_ref IS NULL;

    COMMIT;
EXCEPTION
    WHEN OTHERS THEN
        ROLLBACK;
        RAISE;
END;
/

-- Fin du script 59_insert_droits_media.sql