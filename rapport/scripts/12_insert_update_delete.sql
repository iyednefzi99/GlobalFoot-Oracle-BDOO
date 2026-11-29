-- ============================================================================
-- SCRIPT : Mise à jour - INSERT / UPDATE / DELETE (Complet et corrigé)
-- Projet : GlobalFoot (Oracle Objet-relationnel / SQL3)
-- Réf. : Oracle Corp. (2023) Object-Relational Developer's Guide; Date (2004) Intro. to Database Systems; Booch et al. (2005) UML User Guide.
-- Critère : Mise à jour de la base (INSERT, UPDATE, DELETE)
-- ============================================================================

SET SERVEROUTPUT ON;
SET LINESIZE 250;

SAVEPOINT sp_dml_start;

-- ============================================================================
-- 1. INSERT - Nouveau joueur (ID 201)
-- ============================================================================
DECLARE
    v_cnt        NUMBER := 0;
    v_new_player Joueur_t;
    v_nat_ref    REF AssociationNationale_t;
BEGIN
    SELECT COUNT(*) INTO v_cnt FROM tab_joueur WHERE personne_id = 201;

    IF v_cnt = 0 THEN
        SELECT VALUE(j) INTO v_new_player FROM tab_joueur j WHERE ROWNUM = 1;

        BEGIN
            SELECT REF(c) INTO v_nat_ref
            FROM tab_association_nationale c
            WHERE c.code_fifa = 'ENG' AND ROWNUM = 1;
        EXCEPTION
            WHEN NO_DATA_FOUND THEN
                v_nat_ref := NULL;
        END;

        v_new_player.personne_id              := 201;
        v_new_player.nom                      := 'Bellingham';
        v_new_player.prenom                   := 'Jude';
        v_new_player.date_naissance           := DATE '2003-06-29';
        v_new_player.nationalite_ref          := v_nat_ref;
        v_new_player.fifa_id                  := 'FIFA888888';
        v_new_player.licence_nationale        := 'LIC888888';
        v_new_player.langues                  := 'Anglais';
        v_new_player.telephone_urgence        := '+44712345678';
        v_new_player.nom_agent                := 'Agent D';
        v_new_player.telephone_agent          := '+44798765432';
        v_new_player.salaire_annuel           := 15000000;
        v_new_player.numero_passeport         := 'EF456789';
        v_new_player.statut_visa              := 'Valide';
        v_new_player.certificat_medical       := 0;
        v_new_player.groupe_sanguin           := 'O-';
        v_new_player.est_capitaine            := 0;
        v_new_player.maillot_club             := 5;
        v_new_player.maillot_selection        := 5;
        v_new_player.taille                   := 186.0;
        v_new_player.poids                    := 82.0;
        v_new_player.pied_prefere             := 'DROIT';
        v_new_player.club_employeur_ref       := NULL;
        v_new_player.selection_nationale_ref  := NULL;
        v_new_player.date_fin_contrat         := DATE '2029-06-30';
        v_new_player.clause_liberatoire       := 180000000;
        v_new_player.valeur_marchande         := 250000000;
        v_new_player.poste_principal_ref      := NULL;
        v_new_player.poste_secondaire_ref     := NULL;
        v_new_player.historique_blessures     := NULL;
        v_new_player.dernier_controle_medical := DATE '2026-02-28';
        v_new_player.buts_carriere            := 150;
        v_new_player.passes_carriere          := 60;
        v_new_player.jaunes_carriere          := 8;
        v_new_player.rouges_carriere          := 0;
        v_new_player.selections               := 30;
        v_new_player.buts_selection           := 15;
        v_new_player.droits_image             := 0;
        v_new_player.dernier_test_dopage      := DATE '2026-02-20';
        v_new_player.resultat_dopage          := 'Négatif';
        v_new_player.jersey_history           := jersey_history_tab_t(
            jersey_info_t('2023-2025', 5, 'Real Madrid'),
            jersey_info_t('2025-2026', 5, 'Real Madrid')
        );

        INSERT INTO tab_joueur VALUES v_new_player;
        DBMS_OUTPUT.PUT_LINE('[OK] INSERT joueur ID=201 (Jude Bellingham)');
    ELSE
        DBMS_OUTPUT.PUT_LINE('[INFO] Joueur ID=201 déjà présent, INSERT ignoré.');
    END IF;
EXCEPTION
    WHEN OTHERS THEN
        DBMS_OUTPUT.PUT_LINE('[ERR] INSERT joueur ID=201 : ' || SQLERRM);
END;
/

-- ============================================================================
-- 2. UPDATE - Mises à jour des données
-- ============================================================================
BEGIN
    UPDATE tab_joueur j
    SET j.valeur_marchande = 350000000,
        j.maillot_club = 10
    WHERE j.personne_id = 1;
    DBMS_OUTPUT.PUT_LINE('[OK] UPDATE tab_joueur (ID=1) : ' || SQL%ROWCOUNT || ' ligne(s)');
EXCEPTION
    WHEN OTHERS THEN
        DBMS_OUTPUT.PUT_LINE('[INFO] UPDATE tab_joueur (ID=1) : ' || SQLERRM);
END;
/

BEGIN
    UPDATE tab_staff_medical s
    SET s.salaire_mensuel = 5000.00
    WHERE s.personne_id = 1;
    DBMS_OUTPUT.PUT_LINE('[OK] UPDATE tab_staff_medical (ID=1) : ' || SQL%ROWCOUNT || ' ligne(s)');
EXCEPTION
    WHEN OTHERS THEN
        DBMS_OUTPUT.PUT_LINE('[INFO] UPDATE tab_staff_medical (ID=1) : ' || SQLERRM);
END;
/

BEGIN
    -- Respecte TRG_INT_TAB_CLASSEMENT :
    --   Matchs joués = Victoires + Nuls + Défaites
    --   Points = (Victoires * 3) + Nuls
    UPDATE tab_classement r
    SET r.position = 1,
        r.matchs_joues = 2,
        r.victoires = 2,
        r.nuls = 0,
        r.defaites = 0,
        r.points = (2 * 3) + 0,
        r.derniere_mise_a_jour = SYSDATE
    WHERE r.classement_id = 1;
    DBMS_OUTPUT.PUT_LINE('[OK] UPDATE tab_classement (ID=1) : ' || SQL%ROWCOUNT || ' ligne(s)');
EXCEPTION
    WHEN OTHERS THEN
        DBMS_OUTPUT.PUT_LINE('[INFO] UPDATE tab_classement (ID=1) : ' || SQLERRM);
END;
/

BEGIN
    UPDATE tab_transfert t
    SET t.statut = 'TERMINE',
        t.indemnite_transfert = 200000000.00
    WHERE t.transfert_id = 1;
    DBMS_OUTPUT.PUT_LINE('[OK] UPDATE tab_transfert (ID=1) : ' || SQL%ROWCOUNT || ' ligne(s)');
EXCEPTION
    WHEN OTHERS THEN
        DBMS_OUTPUT.PUT_LINE('[INFO] UPDATE tab_transfert (ID=1) : ' || SQLERRM);
END;
/

BEGIN
    UPDATE tab_cote_match o
    SET o.cote_actuelle = 1.75,
        o.date_maj = TIMESTAMP '2026-10-15 21:00:00'
    WHERE o.cote_id = 1;
    DBMS_OUTPUT.PUT_LINE('[OK] UPDATE tab_cote_match (ID=1) : ' || SQL%ROWCOUNT || ' ligne(s)');
EXCEPTION
    WHEN OTHERS THEN
        DBMS_OUTPUT.PUT_LINE('[INFO] UPDATE tab_cote_match (ID=1) : ' || SQLERRM);
END;
/

BEGIN
    UPDATE tab_joueur p
    SET p.buts_carriere = 35,
        p.jaunes_carriere = 8
    WHERE p.personne_id = 2;
    DBMS_OUTPUT.PUT_LINE('[OK] UPDATE tab_joueur (ID=2) : ' || SQL%ROWCOUNT || ' ligne(s)');
EXCEPTION
    WHEN OTHERS THEN
        DBMS_OUTPUT.PUT_LINE('[INFO] UPDATE tab_joueur (ID=2) : ' || SQLERRM);
END;
/

-- ============================================================================
-- 3. DELETE - Suppressions de données
-- ============================================================================
BEGIN
    DELETE FROM tab_billet b WHERE b.billet_id = 1;
    DBMS_OUTPUT.PUT_LINE('[OK] DELETE tab_billet (ID=1) : ' || SQL%ROWCOUNT || ' ligne(s)');
EXCEPTION
    WHEN OTHERS THEN
        DBMS_OUTPUT.PUT_LINE('[INFO] DELETE tab_billet (ID=1) : ' || SQLERRM);
END;
/

DECLARE
    v_tbl_exists NUMBER := 0;
BEGIN
    SELECT COUNT(*) INTO v_tbl_exists
    FROM user_tables
    WHERE table_name = 'TAB_RAPPORT_RECRUTEMENT';

    IF v_tbl_exists > 0 THEN
        EXECUTE IMMEDIATE 'DELETE FROM tab_rapport_recrutement r WHERE r.rapport_id = 1';
        DBMS_OUTPUT.PUT_LINE('[OK] DELETE tab_rapport_recrutement (ID=1) : ' || SQL%ROWCOUNT || ' ligne(s)');
    ELSE
        DBMS_OUTPUT.PUT_LINE('[INFO] Table TAB_RAPPORT_RECRUTEMENT absente, étape ignorée.');
    END IF;
EXCEPTION
    WHEN OTHERS THEN
        DBMS_OUTPUT.PUT_LINE('[INFO] DELETE tab_rapport_recrutement (ID=1) : ' || SQLERRM);
END;
/

BEGIN
    DELETE FROM tab_evenement_jeu g WHERE g.evenement_id = 2;
    DBMS_OUTPUT.PUT_LINE('[OK] DELETE tab_evenement_jeu (ID=2) : ' || SQL%ROWCOUNT || ' ligne(s)');
EXCEPTION
    WHEN OTHERS THEN
        DBMS_OUTPUT.PUT_LINE('[INFO] DELETE tab_evenement_jeu (ID=2) : ' || SQLERRM);
END;
/

BEGIN
    DELETE FROM tab_tenue t WHERE t.tenue_id = 2;
    DBMS_OUTPUT.PUT_LINE('[OK] DELETE tab_tenue (ID=2) : ' || SQL%ROWCOUNT || ' ligne(s)');
EXCEPTION
    WHEN OTHERS THEN
        DBMS_OUTPUT.PUT_LINE('[INFO] DELETE tab_tenue (ID=2) : ' || SQLERRM);
END;
/

COMMIT;

BEGIN
    DBMS_OUTPUT.PUT_LINE('[OK] Script 12_insert_update_delete.sql terminé et commité.');
END;
/

-- Fin du script 12_insert_update_delete.sql
