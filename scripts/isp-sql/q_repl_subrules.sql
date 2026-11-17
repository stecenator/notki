select PARENTRULENAME, -
        SUBRULENAME, -
        ACTION_TYPE, -
        cast(nodename as char(30)) Node -
    from subrules -
    order by PARENTRULENAME, SUBRULENAME
