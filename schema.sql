-- Database setup for the withdrawal support agent (PostgreSQL with pgvector).
-- For a new, empty database. All data is made up.

CREATE EXTENSION IF NOT EXISTS vector;

CREATE TABLE IF NOT EXISTS doc_chunks (
  id SERIAL PRIMARY KEY,
  source TEXT NOT NULL,
  content TEXT NOT NULL,
  embedding VECTOR(768) NOT NULL
);

CREATE TABLE IF NOT EXISTS users (
  id INT PRIMARY KEY,
  name TEXT NOT NULL,
  token TEXT NOT NULL UNIQUE,
  verified BOOLEAN NOT NULL
);

CREATE TABLE IF NOT EXISTS withdrawals (
  id INT PRIMARY KEY,
  user_id INT NOT NULL REFERENCES users(id),
  amount_usd NUMERIC(12,2) NOT NULL,
  status TEXT NOT NULL,
  requested_on DATE NOT NULL
);

CREATE TABLE IF NOT EXISTS tickets (
  id SERIAL PRIMARY KEY,
  withdrawal_id INT NOT NULL UNIQUE REFERENCES withdrawals(id),
  status TEXT NOT NULL DEFAULT 'proposed' CHECK (status IN ('proposed','approved')),
  summary TEXT,
  created_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE TABLE IF NOT EXISTS tool_logs (
  id SERIAL PRIMARY KEY,
  user_id INT NOT NULL,
  tool TEXT NOT NULL,
  result TEXT NOT NULL,
  created_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE TABLE IF NOT EXISTS chat_messages (
  id SERIAL PRIMARY KEY,
  user_id INT NOT NULL REFERENCES users(id),
  question TEXT NOT NULL,
  answer TEXT NOT NULL,
  created_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE TABLE IF NOT EXISTS usage_logs (
  id SERIAL PRIMARY KEY,
  user_id INT NOT NULL REFERENCES users(id),
  model TEXT NOT NULL,
  seconds REAL NOT NULL,
  input_tokens INT,
  output_tokens INT,
  created_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

-- Demo accounts and withdrawals
INSERT INTO users VALUES
  (1, 'Alice', 'alice-demo-token', true),
  (2, 'Bob', 'bob-demo-token', false)
ON CONFLICT (id) DO NOTHING;

INSERT INTO withdrawals VALUES
  (101, 1, 8000, 'pending', CURRENT_DATE - 10),
  (102, 2, 200, 'pending', CURRENT_DATE - 1)
ON CONFLICT (id) DO NOTHING;
