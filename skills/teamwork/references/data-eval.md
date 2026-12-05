# Data and evaluation checklist

Load for AI or data steps: evals, model choice, cost.

- Write the metric, threshold and baseline down before running anything.
- Build a small gold set of real-looking inputs, including hard and unusual ones; record where each item came from. No real personal data in committed fixtures.
- Eval scripts run with one command and give reproducible results (fixed seeds, pinned settings), always against a simple baseline.
- Keep a held-out split; don't tune prompts on the test set.
- Pick the cheapest model that passes the threshold. Track tokens and cost per step.
- Report sample sizes and uncertainty, not single numbers.
