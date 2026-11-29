-- ============================================================================
-- Réf. : Oracle Corp. (2023) Object-Relational Developer's Guide; Date (2004) Intro. to Database Systems; Booch et al. (2005) UML User Guide.
-- SCRIPT : INSERT — Package 1 : Commission Discipline (Données réelles)
-- Projet : GlobalFoot
-- Sources : lfp.fr, rfef.es, cbf.com.br
-- ============================================================================

SET SERVEROUTPUT ON;

-- Nettoyage préalable pour éviter les doublons
-- Sources données : https://cbf.com.br, https://lfp.fr, https://rfef.es
DELETE FROM tab_commission_discipline;

-- 1. Commission de Discipline de la LFP (France)
INSERT INTO tab_commission_discipline VALUES (
    CommissionDiscipline_t(
        301, 'Commission de Discipline de la LFP', 'Paris, France', 1944,
        'Sébastien Deneux', 'https://lfp.fr', 500000.00, 1,
        1, 12, 'Suspension, Amende, Retrait de points, Huis clos', 'Hebdomadaire',
        (SELECT REF(a) FROM tab_association_nationale a WHERE a.code_fifa = 'FRA')
    )
);

-- 2. Comité de Discipline de la RFEF (Espagne)
INSERT INTO tab_commission_discipline VALUES (
    CommissionDiscipline_t(
        302, 'Comité de Discipline de la RFEF', 'Las Rozas, Espagne', 1913,
        'Carmen Pérez', 'https://rfef.es', 450000.00, 1,
        2, 10, 'Suspension, Amende, Retrait de points, Match à huis clos', 'Hebdomadaire',
        (SELECT REF(a) FROM tab_association_nationale a WHERE a.code_fifa = 'ESP')
    )
);

-- 3. STJD - Supremo Tribunal de Justiça Desportiva (Brésil)
INSERT INTO tab_commission_discipline VALUES (
    CommissionDiscipline_t(
        303, 'STJD - Supremo Tribunal de Justiça Desportiva', 'Rio de Janeiro, Brésil', 1941,
        'Luís Otávio Veríssimo', 'https://cbf.com.br', 800000.00, 1,
        3, 15, 'Suspension, Amende, Retrait de points, Perte de matchs', 'Hebdomadaire',
        (SELECT REF(a) FROM tab_association_nationale a WHERE a.code_fifa = 'BRA')
    )
);

COMMIT;

-- Fin du script 05_insert_commission_discipline.sql