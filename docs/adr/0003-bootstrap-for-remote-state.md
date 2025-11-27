# 3. separate bootstrap for remote state

status: accepted

Remote state needs an S3 bucket and a DynamoDB lock table. Those can't be created by
the same config that uses them as a backend - on a clean account there's nothing to
point `backend "s3"` at yet. I tried keeping the lock table in the storage module and
just wiring the backend to it; that's circular (the table would live inside the state
it's supposed to lock).

So state infra lives in its own `bootstrap/` root module with local state. Apply it
once per env, then the env's `backend "s3"` has a real bucket + table to use. The
lock table moved out of `modules/storage` to here.

Trade-off: it's an extra manual step before the first apply, documented in the
runbook. Standard pattern, but worth writing down since it's the kind of thing you
forget six months later.
