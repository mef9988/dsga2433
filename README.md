# DSGA-2433 Project
This repository contains Mark Freeman's final project submission for DSGA-2433.

## Setup
### Prerequisites
You need `uv`, `docker`, and `docker-compose`.

From the `p4` directory, start the PostgreSQL container:

```
docker-compose up -d
docker logs db
```

The logs should end with `ready to accept connections`.

When you're done, run:

```
docker-compose down -v
```

### Seeding the DB
To populate the workflow tables, run:

```
uv run python seed.py
```

### Running the ML Pipeline
To run the ML pipeline, run:

```
uv run python pipeline.py
```

### Initializing the ORM Layer
To set up the ORM layer, run:

```
uv run python models.py
```

### Launch the Application
To launch the application, run:

```
uv run streamlit run app.py
```
