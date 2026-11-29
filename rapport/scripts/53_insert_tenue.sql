-- ============================================================================
-- Réf. : Oracle Corp. (2023) Object-Relational Developer's Guide; Date (2004) Intro. to Database Systems; Booch et al. (2005) UML User Guide.
-- SCRIPT : Correction trigger PK + INSERT idempotent — Package 8 : Tenue
-- Projet : GlobalFoot
-- ============================================================================

SET SERVEROUTPUT ON;

-- 1. Correction des codes d'erreur (-20000..-20999) dans trg_pk_tab_tenue
CREATE OR REPLACE TRIGGER trg_pk_tab_tenue
BEFORE INSERT ON tab_tenue
FOR EACH ROW
BEGIN
    IF :NEW.club_ref IS NULL THEN
        RAISE_APPLICATION_ERROR(-20852, 'Règle Trigger PK (Tenue) : club_ref ne peut pas être NULL.');
    END IF;

    IF :NEW.saison IS NULL THEN
        RAISE_APPLICATION_ERROR(-20853, 'Règle Trigger PK (Tenue) : saison ne peut pas être NULL.');
    END IF;

    IF :NEW.type_tenue IS NULL THEN
        RAISE_APPLICATION_ERROR(-20854, 'Règle Trigger PK (Tenue) : type_tenue ne peut pas être NULL.');
    END IF;
END;
/

-- 2. Insertion idempotente des tenues (1 à 10) avec résolution sûre de club_ref
DECLARE
    v_club1 REF Club_t;
    v_club2 REF Club_t;
    v_club3 REF Club_t;
    v_cnt   NUMBER;
BEGIN
    SELECT COUNT(*) INTO v_cnt FROM tab_club;
    IF v_cnt = 0 THEN
        RAISE_APPLICATION_ERROR(-20855, 'Impossible d''insérer les tenues : tab_club est vide.');
    END IF;

    BEGIN
        SELECT REF(c) INTO v_club1 FROM tab_club c WHERE c.equipe_id = 1 AND ROWNUM = 1;
    EXCEPTION
        WHEN NO_DATA_FOUND THEN
            SELECT r INTO v_club1
            FROM (
                SELECT REF(x) AS r, ROW_NUMBER() OVER (ORDER BY x.equipe_id) AS rn
                FROM tab_club x
            )
            WHERE rn = 1;
    END;

    BEGIN
        SELECT REF(c) INTO v_club2 FROM tab_club c WHERE c.equipe_id = 2 AND ROWNUM = 1;
    EXCEPTION
        WHEN NO_DATA_FOUND THEN
            BEGIN
                SELECT r INTO v_club2
                FROM (
                    SELECT REF(x) AS r, ROW_NUMBER() OVER (ORDER BY x.equipe_id) AS rn
                    FROM tab_club x
                )
                WHERE rn = 2;
            EXCEPTION
                WHEN NO_DATA_FOUND THEN
                    v_club2 := v_club1;
            END;
    END;

    BEGIN
        SELECT REF(c) INTO v_club3 FROM tab_club c WHERE c.equipe_id = 3 AND ROWNUM = 1;
    EXCEPTION
        WHEN NO_DATA_FOUND THEN
            BEGIN
                SELECT r INTO v_club3
                FROM (
                    SELECT REF(x) AS r, ROW_NUMBER() OVER (ORDER BY x.equipe_id) AS rn
                    FROM tab_club x
                )
                WHERE rn = 3;
            EXCEPTION
                WHEN NO_DATA_FOUND THEN
                    v_club3 := v_club2;
            END;
    END;

    INSERT INTO tab_tenue
    SELECT src.obj
    FROM (
        SELECT Tenue_t(
            1, v_club1, '2026-2027', 'DOMICILE', 'Blanc', 'Noir',
            (SELECT REF(s) FROM tab_sponsor s WHERE s.nom = 'Emirates' AND ROWNUM = 1),
            (SELECT REF(e) FROM tab_equipementier e WHERE e.nom = 'Adidas' AND ROWNUM = 1),
            89.99
        ) AS obj FROM dual
        UNION ALL
        SELECT Tenue_t(
            2, v_club1, '2026-2027', 'EXTERIEUR', 'Noir', 'Blanc',
            (SELECT REF(s) FROM tab_sponsor s WHERE s.nom = 'Emirates' AND ROWNUM = 1),
            (SELECT REF(e) FROM tab_equipementier e WHERE e.nom = 'Adidas' AND ROWNUM = 1),
            89.99
        ) AS obj FROM dual
        UNION ALL
        SELECT Tenue_t(
            3, v_club1, '2026-2027', 'TROISIEME', 'Rose', 'Noir',
            (SELECT REF(s) FROM tab_sponsor s WHERE s.nom = 'Emirates' AND ROWNUM = 1),
            (SELECT REF(e) FROM tab_equipementier e WHERE e.nom = 'Adidas' AND ROWNUM = 1),
            89.99
        ) AS obj FROM dual
        UNION ALL
        SELECT Tenue_t(
            4, v_club1, '2026-2027', 'GARDIEN', 'Jaune', 'Noir',
            (SELECT REF(s) FROM tab_sponsor s WHERE s.nom = 'Emirates' AND ROWNUM = 1),
            (SELECT REF(e) FROM tab_equipementier e WHERE e.nom = 'Adidas' AND ROWNUM = 1),
            79.99
        ) AS obj FROM dual
        UNION ALL
        SELECT Tenue_t(
            5, v_club2, '2026-2027', 'DOMICILE', 'Bleu', 'Rouge',
            (SELECT REF(s) FROM tab_sponsor s WHERE s.nom = 'Qatar Airways' AND ROWNUM = 1),
            (SELECT REF(e) FROM tab_equipementier e WHERE e.nom = 'Nike' AND ROWNUM = 1),
            89.99
        ) AS obj FROM dual
        UNION ALL
        SELECT Tenue_t(
            6, v_club2, '2026-2027', 'EXTERIEUR', 'Blanc', 'Bleu',
            (SELECT REF(s) FROM tab_sponsor s WHERE s.nom = 'Qatar Airways' AND ROWNUM = 1),
            (SELECT REF(e) FROM tab_equipementier e WHERE e.nom = 'Nike' AND ROWNUM = 1),
            89.99
        ) AS obj FROM dual
        UNION ALL
        SELECT Tenue_t(
            7, v_club2, '2026-2027', 'TROISIEME', 'Vert', 'Noir',
            (SELECT REF(s) FROM tab_sponsor s WHERE s.nom = 'Qatar Airways' AND ROWNUM = 1),
            (SELECT REF(e) FROM tab_equipementier e WHERE e.nom = 'Nike' AND ROWNUM = 1),
            89.99
        ) AS obj FROM dual
        UNION ALL
        SELECT Tenue_t(
            8, v_club2, '2026-2027', 'GARDIEN', 'Orange', 'Noir',
            (SELECT REF(s) FROM tab_sponsor s WHERE s.nom = 'Qatar Airways' AND ROWNUM = 1),
            (SELECT REF(e) FROM tab_equipementier e WHERE e.nom = 'Nike' AND ROWNUM = 1),
            79.99
        ) AS obj FROM dual
        UNION ALL
        SELECT Tenue_t(
            9, v_club3, '2026-2027', 'DOMICILE', 'Rouge', 'Blanc',
            (SELECT REF(s) FROM tab_sponsor s WHERE s.nom = 'Booking.com' AND ROWNUM = 1),
            (SELECT REF(e) FROM tab_equipementier e WHERE e.nom = 'Nike' AND ROWNUM = 1),
            89.99
        ) AS obj FROM dual
        UNION ALL
        SELECT Tenue_t(
            10, v_club3, '2026-2027', 'EXTERIEUR', 'Blanc', 'Rouge',
            (SELECT REF(s) FROM tab_sponsor s WHERE s.nom = 'Booking.com' AND ROWNUM = 1),
            (SELECT REF(e) FROM tab_equipementier e WHERE e.nom = 'Nike' AND ROWNUM = 1),
            89.99
        ) AS obj FROM dual
    ) src
    WHERE NOT EXISTS (
        SELECT 1
        FROM tab_tenue dst
        WHERE dst.tenue_id = src.obj.tenue_id
    );

    UPDATE tab_tenue t
    SET club_ref = CASE
            WHEN t.tenue_id BETWEEN 1 AND 4 THEN v_club1
            WHEN t.tenue_id BETWEEN 5 AND 8 THEN v_club2
            ELSE v_club3
        END,
        sponsor_maillot_ref = NVL(
            t.sponsor_maillot_ref,
            (SELECT REF(s) FROM tab_sponsor s
             WHERE s.nom = CASE
                 WHEN t.tenue_id BETWEEN 1 AND 4 THEN 'Emirates'
                 WHEN t.tenue_id BETWEEN 5 AND 8 THEN 'Qatar Airways'
                 ELSE 'Booking.com'
             END AND ROWNUM = 1)
        ),
        logo_equipementier_ref = NVL(
            t.logo_equipementier_ref,
            (SELECT REF(e) FROM tab_equipementier e
             WHERE e.nom = CASE
                 WHEN t.tenue_id BETWEEN 1 AND 4 THEN 'Adidas'
                 ELSE 'Nike'
             END AND ROWNUM = 1)
        )
    WHERE t.tenue_id BETWEEN 1 AND 10
      AND (t.club_ref IS NULL OR t.sponsor_maillot_ref IS NULL OR t.logo_equipementier_ref IS NULL);

    COMMIT;
END;
/
COMMIT;

-- Fin du script 53_insert_tenue.sql
SELECT t.tenue_id,
       DEREF(t.club_ref).nom AS club_nom,
       t.saison,
       t.type_tenue,
       t.couleur_principale,
       t.couleur_secondaire,
       DEREF(t.sponsor_maillot_ref).nom AS sponsor_nom,
       DEREF(t.logo_equipementier_ref).nom AS equipementier_nom,
       t.prix_vente_public
FROM tab_tenue t
ORDER BY t.tenue_id;