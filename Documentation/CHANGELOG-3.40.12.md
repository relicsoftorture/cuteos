# PUPPYOS 3.40.12

- Ship PUPPYTOOL 3.40.12 with the one-time migration for existing PUPPYOS power plans.
- Refine the i7-14700KF / HT-off low-latency plan: E-core minimum processor state is 5%; P-core minimum remains 100%.
- Keep all P- and E-cores unparked, retain the performant-core scheduling policy, and keep C-states enabled.
- Update the fallback powercfg script and exported plan to match.
