# Security and privacy checklist

Load for High-risk changes and anything touching personal data, secrets, auth, untrusted input or LLM output.

- Trace where personal data and secrets flow: sources, storage, prompts, logs, outputs.
- Minimize data: collect only what is needed, keep it only as long as needed.
- Treat all outside input as untrusted, LLM output included: check for SQL, shell and prompt injection, unsafe HTML, path traversal, and data leaking into prompts or logs.
- Secrets live only in environment variables or a git-ignored secrets file, never in code, logs or fixtures.
- New dependencies are needed, maintained, pinned and from a trusted source.
- Check authentication, authorization and least privilege where they exist.
- Tag findings as in `review.md`: a blocking issue is **Important**, a minor one a **Nit**, one the change didn't introduce **Pre-existing**; each with a concrete fix. No vague warnings; no blocking on risks with no realistic path to harm.
