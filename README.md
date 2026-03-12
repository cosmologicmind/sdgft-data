# External Data Sources

This directory contains third-party observational datasets used by the SDGFT
analysis codes.  **These files must NOT be redistributed** in our repositories
due to licensing constraints.  Instead, use the download script below.

## Quick Start

```bash
bash download_data.sh
```

## Datasets

| Directory | Source | Citation | License |
|-----------|--------|----------|---------|
| `gwosc.org/` | [GWOSC](https://gwosc.org) | Abbott et al. (LIGO/Virgo/KAGRA), arXiv:2108.01045 | CC BY 4.0 — no redistribution of bulk data |
| `pantheon_plus/` | [Pantheon+ SH0ES](https://github.com/PantheonPlusSH0ES/DataRelease) | Scolnic et al. 2022, ApJ 938 113 | Data release terms — cite original paper |
| `sparc/` | [SPARC Database](http://astroweb.cwru.edu/SPARC/) | Lelli, McGaugh & Schombert 2016, AJ 152 157 | Academic use — cite original paper |
| `bao/` | SDSS DR12 LRG BAO | Alam et al. (BOSS) 2017, MNRAS 470 2617 | SDSS Data Policy |

## Directory Structure After Download

```
data/
├── bao/
│   ├── sdss_DR12_LRG_BAO_DMDH.dat
│   └── sdss_DR12_LRG_BAO_DMDH_covtot.txt
├── gwosc.org/
│   ├── GW150914/
│   ├── GW151226/
│   ├── GW170104/
│   ├── GW170608/
│   ├── GW170814/
│   ├── GW170817/
│   ├── GW190412/
│   ├── GW190521/
│   ├── GW190814/
│   └── ...
├── pantheon_plus/
│   ├── Pantheon+SH0ES.dat
│   ├── Pantheon+SH0ES_STAT+SYS.cov
│   ├── Pantheon+SH0ES_STATONLY.cov
│   └── pantheon_plus.csv
├── sparc/
│   ├── SPARC_Lelli2016c.mrt
│   ├── MassModels_Lelli2016c.mrt
│   ├── Rotmod_LTG/
│   └── sparc_database/
└── Planetary Orbits & Ephemerides/
```
