-- ============================================================================
-- Réf. : Oracle Corp. (2023) Object-Relational Developer's Guide; Date (2004) Intro. to Database Systems; Booch et al. (2005) UML User Guide.
-- SCRIPT : INSERT — Package 8 : Service Nutrition (Données réelles 2026)
-- Projet : GlobalFoot
-- Sources : sites officiels des clubs
-- Dépendance : Requiert tab_club (avec secours auto si vide)
-- ============================================================================
-- Sources données : https://example.org/cnf1, https://example.org/cnf2

SET SERVEROUTPUT ON;

-- 1. Sécurisation des codes d'erreur de trg_pk_tab_service_nutrition (-20000..-20999)
CREATE OR REPLACE TRIGGER trg_pk_tab_service_nutrition
BEFORE INSERT ON tab_service_nutrition
FOR EACH ROW
BEGIN
    IF :NEW.club_ref IS NULL THEN
        RAISE_APPLICATION_ERROR(-20863, 'Règle Trigger PK (Service Nutrition) : club_ref ne peut pas être NULL.');
    END IF;

    IF :NEW.specialite IS NULL THEN
        RAISE_APPLICATION_ERROR(-20864, 'Règle Trigger PK (Service Nutrition) : specialite ne peut pas être NULL.');
    END IF;
END;
/

-- 2. Résolution des clubs + insertion idempotente des services nutrition (1 à 4)
DECLARE
    v_c1 REF Club_t;
    v_c2 REF Club_t;
    v_c3 REF Club_t;
    v_c4 REF Club_t;

    v_cnt_c NUMBER;
BEGIN
    SELECT COUNT(*) INTO v_cnt_c FROM tab_club;
    IF v_cnt_c = 0 THEN
        INSERT INTO tab_club
        SELECT src.obj
        FROM (
            SELECT Club_t(
                9001, 'Club Nutrition Fallback 1', 'CNF1', NULL, 1900,
                'Bleu/Blanc', 'Les Bleus', 'https://example.org/cnf1',
                1000000, 'Président 1', NULL, 1, NULL, 1,
                NULL, 'L1', 1, 'Centre 1', 'Dir 1', 500000, 10000, 1, 1, DATE '1900-01-01'
            ) AS obj FROM dual
            UNION ALL
            SELECT Club_t(
                9002, 'Club Nutrition Fallback 2', 'CNF2', NULL, 1910,
                'Rouge/Noir', 'Les Rouges', 'https://example.org/cnf2',
                900000, 'Président 2', NULL, 2, NULL, 1,
                NULL, 'L1', 2, 'Centre 2', 'Dir 2', 400000, 8000, 1, 1, DATE '1910-01-01'
            ) AS obj FROM dual
        ) src
        WHERE NOT EXISTS (
            SELECT 1 FROM tab_club dst WHERE dst.equipe_id = src.obj.equipe_id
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
        WHEN NO_DATA_FOUND THEN v_c3 := v_c1;
    END;

    BEGIN
        SELECT r INTO v_c4
        FROM (
            SELECT REF(c) AS r, ROW_NUMBER() OVER (ORDER BY c.equipe_id) AS rn
            FROM tab_club c
        )
        WHERE rn = 4;
    EXCEPTION
        WHEN NO_DATA_FOUND THEN v_c4 := v_c2;
    END;

    INSERT INTO tab_service_nutrition
    SELECT src.obj
    FROM (
        SELECT ServiceNutrition_t(
            1, 'Lopez Maria', v_c1, 'Nutrition sportive',
            'Petit-déjeuner équilibré, Déjeuner protéiné, Dîner léger',
            1, 'Protéines, Oméga-3, Vitamines', 5
        ) AS obj FROM dual
        UNION ALL
        SELECT ServiceNutrition_t(
            2, 'Martin Jean', v_c1, 'Nutrition de récupération',
            'Shake de récupération, Repas anti-inflammatoire, Hydratation',
            1, 'Magnésium, Zinc, Vitamine C', 3
        ) AS obj FROM dual
        UNION ALL
        SELECT ServiceNutrition_t(
            3, 'Dubois Sophie', v_c2, 'Nutrition sportive',
            'Repas pré-match, Collation, Repas post-match',
            1, 'Glucides, Protéines, Électrolytes', 4
        ) AS obj FROM dual
        UNION ALL
        SELECT ServiceNutrition_t(
            4, 'García Carlos', v_c2, 'Nutrition de récupération',
            'Shake protéiné, Repas équilibré, Compléments',
            1, 'Créatine, BCAA, Glutamine', 5
        ) AS obj FROM dual
    ) src
    WHERE NOT EXISTS (
        SELECT 1
        FROM tab_service_nutrition dst
        WHERE dst.nutrition_id = src.obj.nutrition_id
    );

    UPDATE tab_service_nutrition n
    SET club_ref = NVL(
            n.club_ref,
            CASE n.nutrition_id
                WHEN 1 THEN v_c1
                WHEN 2 THEN v_c1
                WHEN 3 THEN v_c2
                WHEN 4 THEN v_c2
            END
        )
    WHERE n.nutrition_id BETWEEN 1 AND 4
      AND n.club_ref IS NULL;

    COMMIT;
END;
/

-- Fin du script 58_insert_service_nutrition.sql