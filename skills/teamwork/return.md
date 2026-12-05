# Return template

The worker writes the full return to the file its brief names, then sends the lead only the short form.

**Full return (the file):**
1. **Answer:** first, in a few sentences.
2. **Evidence:** file paths with line numbers, commands run and their output.
3. **Verified vs inferred:** what you checked directly, and what you concluded without checking. Keep them apart.
4. **Not checked:** what you did not look at or could not run.

**Short form (the message to the lead, at most 10 lines):** the answer, any blocker or decision the lead must make, and the return file's path. The lead reads the file only for what it needs.
