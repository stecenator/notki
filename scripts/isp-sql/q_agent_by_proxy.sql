select cast(node_name as varchar(45)) Agent, -
        cast(proxy_target as varchar(45)) Target -
    from nodes -
    where proxy_target notnull