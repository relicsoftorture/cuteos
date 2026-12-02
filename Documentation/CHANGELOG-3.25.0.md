# PUPPYOS 3.25.0

- Power plan renamed "PUPPYOS" - "For all the good boys." (same GUID, PUPPYTOOL still finds it).
- Checked against the Lumin power plan guide: every setting from it was already in the PUPPYOS
  plan except Deep Sleep (Idle Resiliency) - now Disabled. Kept PUPPYOS's value where the guide
  differs: Heterogeneous short running thread scheduling policy stays "Prefer performant
  processors" (the guide's "All processors" lets short game threads land on E-cores).
