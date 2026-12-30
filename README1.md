# Withdrawal support agent

A demo agent that explains delayed withdrawals and proposes support tickets for staff to approve. All accounts, policies and money are made up.

**Live demo:** https://support-agent-o6cd.onrender.com (free hosting, so the first visit can take about a minute)

## How it works

```mermaid
flowchart LR
    U\[Customer page] --> A\[FastAPI: check token and rate limit]
    A --> R\[Policy search: Neon pgvector]
    R --> M\[Gemini]
    M <--> T\[Tools: read withdrawals, propose ticket]
    T --> D\[(Neon PostgreSQL)]
    S\[Staff page] --> P\[Approve ticket] --> D
```

* **AI:** finds relevant policy text, chooses tools and writes the explanation.
* **Code:** decides who the user is, what they can see and whether a ticket is allowed.
* **Staff:** approve tickets. The model has no approval tool.

## Safety

* The user ID comes from the token, never from the model.
* One ticket per withdrawal, enforced by the database.
* Tool calls are logged.
* Limits of 6 questions a minute per user and 100 a day in total.

## Tests

`tests.py` runs 15 cases against a local server: policy answers, tool use, unknown questions, attacks and access control.

The first run passed 13 of 15. Both failures were correct answers that the checker did not recognise, so the checker was fixed. The next runs passed 15 of 15.

Manual testing later found an answer saying a ticket was both approved and awaiting approval. The status wording was moved from the prompt into code.

## Run it

Create `.env` with `GEMINI\_API\_KEY`, `DATABASE\_URL` and `STAFF\_TOKEN`, then:

```
docker build -t support-agent .
docker run --rm -p 8000:8000 --env-file .env support-agent
```

The database needs the pgvector extension and the tables `doc\_chunks`, `users`, `withdrawals`, `tickets`, `tool\_logs` and `chat\_messages`. Policy changes pushed to `docs/` are imported by GitHub Actions. The last 3 exchanges are kept per user as chat memory. Run `ingest.py` to load the files in `docs/`.

## Limitations

* Demo tokens instead of real login.
* Rate limits are held in memory and reset on restart.
* Business days ignore public holidays.
* Document import rebuilds every chunk when a file changes.
* Chat memory keeps only the last 3 exchanges, with no automatic deletion.
* The database setup SQL is not yet in this repository.
* A small test set does not prove the agent is secure.

## How it was built

Built with AI assistance for guidance and code. I set up the services, ran the tests and deployed it.

