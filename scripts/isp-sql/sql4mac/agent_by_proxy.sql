SELECT Agent, Target FROM ( -
    SELECT 0 AS sort_order, 'Agent' AS Agent, 'Target' AS Target -
        FROM status -
    UNION ALL -
    SELECT 1 AS sort_order, -
           CAST(node_name AS VARCHAR(45)) AS Agent, -
           CAST(proxy_target AS VARCHAR(45)) AS Target -
        FROM nodes -
        WHERE proxy_target IS NOT NULL -
) -
ORDER BY sort_order, Agent
