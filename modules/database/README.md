# database

RDS Postgres 16 - subnet group, parameter group, and the instance. Prod gets multi-AZ
and backups; dev is a single `db.t3.micro`. Password comes in as a sensitive variable,
never defaulted in prod.
