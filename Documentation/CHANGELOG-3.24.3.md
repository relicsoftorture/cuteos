# PUPPYOS 3.24.3

- No interrupt affinity at all again (the NIC pin added in 3.24.2 is removed; Windows decides).
  Apply-Network.ps1 -Unpin removes a NIC interrupt / RSS CPU pin that is already set.
