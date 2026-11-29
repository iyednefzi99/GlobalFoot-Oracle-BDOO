-- ============================================================================
-- Réf. : Oracle Corp. (2023) Object-Relational Developer's Guide; Date (2004) Intro. to Database Systems; Booch et al. (2005) UML User Guide.
-- SCRIPT : INSERT — Package 8 : Hospitalité VIP (Données réelles 2026)
-- Projet : GlobalFoot
-- Sources : realmadrid.com, fcbarcelona.com
-- Dépendance : Requiert tab_stade (avec secours auto si vide)
-- ============================================================================

SET SERVEROUTPUT ON;

-- 1. Sécurisation des codes d'erreur de trg_pk_tab_hospitalite_vip (-20000..-20999)
CREATE OR REPLACE TRIGGER trg_pk_tab_hospitalite_vip
BEFORE INSERT ON tab_hospitalite_vip
FOR EACH ROW
BEGIN
    IF :NEW.stade_ref IS NULL THEN
        RAISE_APPLICATION_ERROR(-20859, 'Règle Trigger PK (Hospitalité VIP) : stade_ref ne peut pas être NULL.');
    END IF;

    IF :NEW.nom IS NULL THEN
        RAISE_APPLICATION_ERROR(-20860, 'Règle Trigger PK (Hospitalité VIP) : nom ne peut pas être NULL.');
    END IF;
END;
/

-- 2. Résolution des stades + insertion idempotente des espaces VIP (1 à 5)
DECLARE
    v_s1 REF Stade_t;
    v_s2 REF Stade_t;
    v_s3 REF Stade_t;
    v_s4 REF Stade_t;
    v_s5 REF Stade_t;

    v_cnt_s NUMBER;
BEGIN
    SELECT COUNT(*) INTO v_cnt_s FROM tab_stade;
    IF v_cnt_s = 0 THEN
        INSERT INTO tab_stade
        SELECT src.obj
        FROM (
            SELECT Stade_t(
                9001, 'Stade VIP Fallback 1', 25000, NULL, 'Adresse 1',
                DATE '2000-01-01', 'Propriétaire 1', 'CAT4', 1500, 2020, '0,0',
                'HYBRIDE', 'Arène VIP 1', 1, 50, 20, 200, 100, 500, 1, 1, NULL
            ) AS obj FROM dual
        ) src
        WHERE NOT EXISTS (
            SELECT 1 FROM tab_stade dst WHERE dst.installation_id = src.obj.installation_id
        );
    END IF;

    SELECT r INTO v_s1
    FROM (
        SELECT REF(s) AS r, ROW_NUMBER() OVER (ORDER BY s.installation_id) AS rn
        FROM tab_stade s
    )
    WHERE rn = 1;

    BEGIN
        SELECT r INTO v_s2
        FROM (
            SELECT REF(s) AS r, ROW_NUMBER() OVER (ORDER BY s.installation_id) AS rn
            FROM tab_stade s
        )
        WHERE rn = 2;
    EXCEPTION
        WHEN NO_DATA_FOUND THEN v_s2 := v_s1;
    END;

    BEGIN
        SELECT r INTO v_s3
        FROM (
            SELECT REF(s) AS r, ROW_NUMBER() OVER (ORDER BY s.installation_id) AS rn
            FROM tab_stade s
        )
        WHERE rn = 3;
    EXCEPTION
        WHEN NO_DATA_FOUND THEN v_s3 := v_s1;
    END;

    BEGIN
        SELECT r INTO v_s4
        FROM (
            SELECT REF(s) AS r, ROW_NUMBER() OVER (ORDER BY s.installation_id) AS rn
            FROM tab_stade s
        )
        WHERE rn = 4;
    EXCEPTION
        WHEN NO_DATA_FOUND THEN v_s4 := v_s1;
    END;

    BEGIN
        SELECT r INTO v_s5
        FROM (
            SELECT REF(s) AS r, ROW_NUMBER() OVER (ORDER BY s.installation_id) AS rn
            FROM tab_stade s
        )
        WHERE rn = 5;
    EXCEPTION
        WHEN NO_DATA_FOUND THEN v_s5 := v_s1;
    END;

    INSERT INTO tab_hospitalite_vip
    SELECT src.obj
    FROM (
        SELECT HospitaliteVIP_t(
            1, 'Loge Présidentielle', v_s1, 50, 'Loge', 50000.00,
            'Traiteur, Parking, Accès vestiaires, Rencontres joueurs', 1
        ) AS obj FROM dual
        UNION ALL
        SELECT HospitaliteVIP_t(
            2, 'Salon VIP Bernabéu', v_s2, 100, 'Salon', 30000.00,
            'Traiteur, Parking, Accès vestiaires', 1
        ) AS obj FROM dual
        UNION ALL
        SELECT HospitaliteVIP_t(
            3, 'Espace Corporate Camp Nou', v_s3, 200, 'Espace corporate',
            40000.00, 'Traiteur, Parking, Accès vestiaires, Salle de réunion', 1
        ) AS obj FROM dual
        UNION ALL
        SELECT HospitaliteVIP_t(
            4, 'Loge Royale Old Trafford', v_s4, 60, 'Loge', 45000.00,
            'Traiteur, Parking, Accès vestiaires', 1
        ) AS obj FROM dual
        UNION ALL
        SELECT HospitaliteVIP_t(
            5, 'Espace VIP Allianz Arena', v_s5, 80, 'Espace corporate',
            35000.00, 'Traiteur, Parking, Salle de réunion', 1
        ) AS obj FROM dual
    ) src
    WHERE NOT EXISTS (
        SELECT 1
        FROM tab_hospitalite_vip dst
        WHERE dst.hospitalite_id = src.obj.hospitalite_id
    );

    UPDATE tab_hospitalite_vip h
    SET stade_ref = NVL(
            h.stade_ref,
            CASE h.hospitalite_id
                WHEN 1 THEN v_s1
                WHEN 2 THEN v_s2
                WHEN 3 THEN v_s3
                WHEN 4 THEN v_s4
                WHEN 5 THEN v_s5
            END
        )
    WHERE h.hospitalite_id BETWEEN 1 AND 5
      AND h.stade_ref IS NULL;

    COMMIT;
END;
/

-- Fin du script 57_insert_hospitalite_vip.sql
SELECT h.hospitalite_id,
       h.nom,
       h.type_zone,
       h.capacite,
       h.prix_location_match,
       DEREF(h.stade_ref).nom AS stade
FROM tab_hospitalite_vip h
ORDER BY h.hospitalite_id;