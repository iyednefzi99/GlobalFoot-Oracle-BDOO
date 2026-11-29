-- ============================================================================
-- Réf. : Oracle Corp. (2023) Object-Relational Developer's Guide; Date (2004) Intro. to Database Systems; Booch et al. (2005) UML User Guide.
-- SCRIPT : INSERT — Package 1 : Commission Arbitrage (Données réelles)
-- Projet : GlobalFoot
-- Sources : fff.fr, rfef.es, cbf.com.br
-- ============================================================================

SET SERVEROUTPUT ON;

-- Nettoyage préalable pour éviter les doublons
-- Sources données : https://cbf.com.br, https://fff.fr, https://rfef.es
DELETE FROM tab_commission_arbitrage;

-- 1. Commission Fédérale des Arbitres (France)
INSERT INTO tab_commission_arbitrage VALUES (
    CommissionArbitrage_t(
        401, 'Commission Fédérale des Arbitres (CFA)', 'Paris, France', 1919,
        'Antony Gautier', 'https://fff.fr', 1200000.00, 1,
        1, 280, 'International, National, Régional, Féminin', 1, 1,
        (SELECT REF(a) FROM tab_association_nationale a WHERE a.code_fifa = 'FRA')
    )
);

-- 2. Comité Technique des Arbitres (Espagne)
INSERT INTO tab_commission_arbitrage VALUES (
    CommissionArbitrage_t(
        402, 'Comité Técnico de Árbitros (CTA)', 'Las Rozas, Espagne', 1913,
        'Luis Medina Cantalejo', 'https://rfef.es', 1500000.00, 1,
        2, 220, 'International, National, Autonómico', 1, 1,
        (SELECT REF(a) FROM tab_association_nationale a WHERE a.code_fifa = 'ESP')
    )
);

-- 3. Comissão de Arbitragem da CBF (Brésil)
INSERT INTO tab_commission_arbitrage VALUES (
    CommissionArbitrage_t(
        403, 'Comissão de Arbitragem da CBF', 'Rio de Janeiro, Brésil', 1914,
        'Wilson Seneme', 'https://cbf.com.br', 1100000.00, 1,
        3, 180, 'FIFA, CBF, Estadual', 1, 1,
        (SELECT REF(a) FROM tab_association_nationale a WHERE a.code_fifa = 'BRA')
    )
);

COMMIT;

-- Fin du script 06_insert_commission_arbitrage.sql