# PUPPYOS 3.10.3

- Fixed XG270-PUPPYOS-240-fastscan.bin: its vertical front porch overflowed the 6-bit EDID field, so CRU dropped the 240 Hz entry. The extra blanking is now in the back porch.
