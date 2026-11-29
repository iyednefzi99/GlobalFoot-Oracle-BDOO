-- ============================================================================
-- SCRIPT : Tests UPDATE et DELETE - GLOBALFOOT
-- Projet : GlobalFoot (Oracle Objet-relationnel / SQL3)
-- Critère : Mise à jour (INSERT INTO, UPDATE et/ou DELETE)
-- ============================================================================

SET SERVEROUTPUT ON;
SET DEFINE OFF;

PROMPT ============================================================================
PROMPT  TESTS UPDATE / DELETE - GLOBALFOOT
PROMPT ============================================================================

-- ============================================================================
-- TESTS UPDATE
-- ============================================================================

PROMPT ---
PROMPT Test UPDATE sur tab_confederation
PROMPT ---

UPDATE tab_confederation
SET coefficient_uefa = 85.50
WHERE code_abbr = 'UEFA'
RETURNING nom, coefficient_uefa INTO :nom_conf, :coef_conf;

PROMPT Confédération UEFA mise à jour : coefficient = 85.50

-- ============================================================================

PROMPT ---
PROMPT Test UPDATE sur tab_club (budget)
PROMPT ---

UPDATE tab_club
SET budget = budget * 1.10
WHERE nom = 'Paris Saint-Germain'
RETURNING nom, budget INTO :nom_club, :budget_club;

PROMPT Club Paris Saint-Germain mis à jour : budget augmenté de 10%

-- ============================================================================

PROMPT ---
PROMPT Test UPDATE sur tab_match (score)
PROMPT ---

DECLARE
    v_match Match_t;
BEGIN
    SELECT VALUE(m) INTO v_match FROM tab_match m WHERE ROWNUM = 1 FOR UPDATE;
    v_match.setMatchFinished(2, 1);
    UPDATE tab_match m SET VALUE(m) = v_match WHERE m.match_id = v_match.match_id;
    DBMS_OUTPUT.PUT_LINE('Match mis à jour : score 2-1, statut TERMINE');
END;
/

-- ============================================================================
-- TESTS DELETE
-- ============================================================================

PROMPT ---
PROMPT Test DELETE sur tab_billet (billet non vendu)
PROMPT ---

DELETE FROM tab_billet
WHERE est_vendu = 0
AND prix > 100;

PROMPT Billets non vendus (> 100) supprimés.

-- ============================================================================
-- FIN
-- ============================================================================

PROMPT ============================================================================
PROMPT  TESTS UPDATE / DELETE TERMINÉS
PROMPT ============================================================================

COMMIT;

-- Fin du script 12_insert_update_delete.sql
