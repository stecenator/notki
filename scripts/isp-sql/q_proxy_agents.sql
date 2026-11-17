select cast(node_name as char(45)) Target, -
        cast(proxy_agent as char(65)) Agents -
    from nodes -
    where proxy_agent notnull