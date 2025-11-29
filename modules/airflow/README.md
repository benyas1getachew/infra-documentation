# airflow

Airflow webserver as an ECS service. Started out targeting MWAA, but LocalStack
doesn't emulate it (the mwaa block is still in here commented out as a reminder), so
this runs the containers on ECS instead.
