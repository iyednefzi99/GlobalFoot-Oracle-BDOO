-- ============================================================================
-- Réf. : Oracle Corp. (2023) Object-Relational Developer's Guide; Date (2004) Intro. to Database Systems; Booch et al. (2005) UML User Guide.
-- SCRIPT : INSERT — Package 8 : Service Sécurité (Données réelles 2026)
-- Projet : GlobalFoot
-- Sources : sites officiels des stades
-- Dépendance : Requiert tab_match (avec secours auto si vide)
-- ============================================================================

SET SERVEROUTPUT ON;

DECLARE
    v_m1 REF Match_t;
    v_m2 REF Match_t;
    v_m3 REF Match_t;

    v_cnt_m NUMBER;
BEGIN
    SELECT COUNT(*) INTO v_cnt_m FROM tab_match;
    IF v_cnt_m = 0 THEN
        INSERT INTO tab_match
        SELECT src.obj
        FROM (
            SELECT Match_t(
                9001,
                SYSTIMESTAMP + 1,
                SYSTIMESTAMP + 1,
                'PROGRAMME',
                0, 0,
                0, 0,
                0, 0,
                0,
                'CLAIR',
                'Canal+',
                NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL
            ) AS obj FROM dual
        ) src
        WHERE NOT EXISTS (
            SELECT 1 FROM tab_match dst WHERE dst.match_id = src.obj.match_id
        );
    END IF;

    SELECT r INTO v_m1
    FROM (
        SELECT REF(m) AS r, ROW_NUMBER() OVER (ORDER BY m.match_id) AS rn
        FROM tab_match m
    )
    WHERE rn = 1;

    BEGIN
        SELECT r INTO v_m2
        FROM (
            SELECT REF(m) AS r, ROW_NUMBER() OVER (ORDER BY m.match_id) AS rn
            FROM tab_match m
        )
        WHERE rn = 2;
    EXCEPTION
        WHEN NO_DATA_FOUND THEN v_m2 := v_m1;
    END;

    BEGIN
        SELECT r INTO v_m3
        FROM (
            SELECT REF(m) AS r, ROW_NUMBER() OVER (ORDER BY m.match_id) AS rn
            FROM tab_match m
        )
        WHERE rn = 3;
    EXCEPTION
        WHEN NO_DATA_FOUND THEN v_m3 := v_m1;
    END;

    INSERT INTO tab_service_securite
    SELECT src.obj
    FROM (
        SELECT ServiceSecurite_t(1, 'Martin Pierre', 'Agent de sécurité', v_m1, 'Tribune Ouest', 8) AS obj FROM dual
        UNION ALL
        SELECT ServiceSecurite_t(2, 'Durand Sophie', 'Chef de poste', v_m1, 'Tribune Est', 10) AS obj FROM dual
        UNION ALL
        SELECT ServiceSecurite_t(3, 'Moreau Jean', 'Agent de sécurité', v_m2, 'Parking', 6) AS obj FROM dual
        UNION ALL
        SELECT ServiceSecurite_t(4, 'Petit Claire', 'Agent de sécurité', v_m2, 'Tribune Nord', 8) AS obj FROM dual
        UNION ALL
        SELECT ServiceSecurite_t(5, 'Leroy Thomas', 'Chef de poste', v_m3, 'Entrée Principale', 10) AS obj FROM dual
        UNION ALL
        SELECT ServiceSecurite_t(6, 'Moreau Julie', 'Agent de sécurité', v_m3, 'Vestiaires', 6) AS obj FROM dual
    ) src
    WHERE NOT EXISTS (
        SELECT 1
        FROM tab_service_securite dst
        WHERE dst.securite_id = src.obj.securite_id
    );

    UPDATE tab_service_securite s
    SET match_ref = NVL(
            s.match_ref,
            CASE s.securite_id
                WHEN 1 THEN v_m1
                WHEN 2 THEN v_m1
                WHEN 3 THEN v_m2
                WHEN 4 THEN v_m2
                WHEN 5 THEN v_m3
                WHEN 6 THEN v_m3
            END
        )
    WHERE s.securite_id BETWEEN 1 AND 6
      AND s.match_ref IS NULL;

    COMMIT;
END;
/

-- Fin du script 56_insert_service_securite.sql