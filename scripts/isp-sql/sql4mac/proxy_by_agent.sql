SELECT Target, Agents FROM ( -
    SELECT 0 AS sort_order, 'Target' AS Target, 'Agents' AS Agents -
        FROM status -
    UNION ALL -
    SELECT 1 AS sort_order, -
           CAST(node_name AS VARCHAR(45)) AS Target, -
           CAST(proxy_agent AS VARCHAR(45)) AS Agents -
        FROM nodes -
        WHERE proxy_agent IS NOT NULL -
) -
ORDER BY sort_order, Target