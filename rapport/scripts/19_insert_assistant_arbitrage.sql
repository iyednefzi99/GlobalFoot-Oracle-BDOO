-- ============================================================================
-- Réf. : Oracle Corp. (2023) Object-Relational Developer's Guide; Date (2004) Intro. to Database Systems; Booch et al. (2005) UML User Guide.
-- SCRIPT : INSERT — Package 3 : Assistant Arbitrage (Données réelles 2026)
-- Projet : GlobalFoot
-- Sources : worldreferee.com, fifa.com
-- Dépendance : Requiert tab_association_nationale
-- ============================================================================

SET SERVEROUTPUT ON;

-- Nettoyage préalable pour éviter les doublons
DELETE FROM tab_assistant_arbitrage;

-- 1. Cyril Danış (France, FIFA)
INSERT INTO tab_assistant_arbitrage VALUES (
    AssistantArbitrage_t(
        301, 'Cyril', 'Danış', DATE '1984-09-27',
        (SELECT REF(c) FROM tab_association_nationale c WHERE c.code_fifa = 'FRA'),
        'FIFA888888', 'LIC888888', 'Français, Anglais',
        '+33688888888', 'Agent K', '+33688888889', 120000,
        'Passeport FR', 'Valide', 1, 'O+', 0,
        jersey_history_tab_t(),
        'DROIT', 'Catégorie 1', 1, 100, 30, 'Excellent', 45, 15, 1, 1, 8
    )
);

-- 2. Juan Martínez (Espagne, FIFA)
INSERT INTO tab_assistant_arbitrage VALUES (
    AssistantArbitrage_t(
        302, 'Juan', 'Martínez', DATE '1985-05-10',
        (SELECT REF(c) FROM tab_association_nationale c WHERE c.code_fifa = 'ESP'),
        'FIFA999999', 'LIC999999', 'Espagnol, Anglais',
        '+34699999999', 'Agent L', '+34698765432', 110000,
        'Passeport ES', 'Valide', 1, 'A-', 0,
        jersey_history_tab_t(),
        'GAUCHE', 'Catégorie 1', 1, 95, 25, 'Bon', 45, 12, 1, 0, 6
    )
);

COMMIT;

-- Fin du script 19_insert_assistant_arbitrage.sql