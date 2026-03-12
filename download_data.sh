#!/usr/bin/env bash
# ──────────────────────────────────────────────────────────────────
# download_data.sh — Download external datasets for SDGFT analyses
#
# Usage:  bash download_data.sh [--all | --bao | --pantheon | --sparc | --gwosc]
#         (default: --all)
#
# These datasets are NOT included in the repository due to licensing.
# Please cite the original authors when using these data.
# ──────────────────────────────────────────────────────────────────
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
DATA_DIR="${SCRIPT_DIR}"

# ── Colours ───────────────────────────────────────────────────────
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m'

info()  { echo -e "${GREEN}[INFO]${NC}  $*"; }
warn()  { echo -e "${YELLOW}[WARN]${NC}  $*"; }

# ── BAO (SDSS DR12 LRG) ──────────────────────────────────────────
download_bao() {
    local dir="${DATA_DIR}/bao"
    mkdir -p "$dir"
    if [[ -f "$dir/sdss_DR12_LRG_BAO_DMDH.dat" ]]; then
        info "BAO data already present — skipping."
        return
    fi
    info "Downloading SDSS DR12 LRG BAO data..."
    # Source: https://svn.sdss.org/public/data/eboss/DR12combined/
    curl -fSL -o "$dir/sdss_DR12_LRG_BAO_DMDH.dat" \
        "https://svn.sdss.org/public/data/eboss/DR12combined/BAO_consensus_results/sdss_DR12_LRG_BAO_DMDH.dat"
    curl -fSL -o "$dir/sdss_DR12_LRG_BAO_DMDH_covtot.txt" \
        "https://svn.sdss.org/public/data/eboss/DR12combined/BAO_consensus_covtot_dM_Hz/sdss_DR12_LRG_BAO_DMDH_covtot.txt"
    info "BAO download complete."
    echo "  Citation: Alam et al. (BOSS), MNRAS 470, 2617 (2017)"
}

# ── Pantheon+ SH0ES ──────────────────────────────────────────────
download_pantheon() {
    local dir="${DATA_DIR}/pantheon_plus"
    mkdir -p "$dir"
    if [[ -f "$dir/Pantheon+SH0ES.dat" ]]; then
        info "Pantheon+ data already present — skipping."
        return
    fi
    info "Downloading Pantheon+ SH0ES data..."
    local base="https://raw.githubusercontent.com/PantheonPlusSH0ES/DataRelease/main/Pantheon%2B_Data/4_DISTANCES_AND_டOVARIANCES"
    # Direct from the official GitHub release
    curl -fSL -o "$dir/Pantheon+SH0ES.dat" \
        "https://raw.githubusercontent.com/PantheonPlusSH0ES/DataRelease/main/Pantheon%2B_Data/4_DISTANCES_AND_COVARIANCES/Pantheon%2BSH0ES.dat"
    curl -fSL -o "$dir/Pantheon+SH0ES_STAT+SYS.cov" \
        "https://raw.githubusercontent.com/PantheonPlusSH0ES/DataRelease/main/Pantheon%2B_Data/4_DISTANCES_AND_COVARIANCES/Pantheon%2BSH0ES_STAT%2BSYS.cov"
    curl -fSL -o "$dir/Pantheon+SH0ES_STATONLY.cov" \
        "https://raw.githubusercontent.com/PantheonPlusSH0ES/DataRelease/main/Pantheon%2B_Data/4_DISTANCES_AND_COVARIANCES/Pantheon%2BSH0ES_STATONLY.cov"
    info "Pantheon+ download complete."
    echo "  Citation: Scolnic et al., ApJ 938, 113 (2022)"
}

# ── SPARC ─────────────────────────────────────────────────────────
download_sparc() {
    local dir="${DATA_DIR}/sparc"
    mkdir -p "$dir"
    if [[ -f "$dir/SPARC_Lelli2016c.mrt" ]]; then
        info "SPARC data already present — skipping."
        return
    fi
    info "Downloading SPARC galaxy database..."
    curl -fSL -o "$dir/SPARC_Lelli2016c.mrt" \
        "http://astroweb.cwru.edu/SPARC/SPARC_Lelli2016c.mrt"
    curl -fSL -o "$dir/MassModels_Lelli2016c.mrt" \
        "http://astroweb.cwru.edu/SPARC/MassModels_Lelli2016c.mrt"
    # Rotation curves (bulk tar)
    if command -v wget &>/dev/null; then
        wget -q -P "$dir/" "http://astroweb.cwru.edu/SPARC/Rotmod_LTG.zip" && \
        unzip -qo "$dir/Rotmod_LTG.zip" -d "$dir/" && rm -f "$dir/Rotmod_LTG.zip"
    else
        curl -fSL -o "$dir/Rotmod_LTG.zip" "http://astroweb.cwru.edu/SPARC/Rotmod_LTG.zip" && \
        unzip -qo "$dir/Rotmod_LTG.zip" -d "$dir/" && rm -f "$dir/Rotmod_LTG.zip"
    fi
    info "SPARC download complete."
    echo "  Citation: Lelli, McGaugh & Schombert, AJ 152, 157 (2016)"
}

# ── GWOSC ─────────────────────────────────────────────────────────
download_gwosc() {
    local dir="${DATA_DIR}/gwosc.org"
    mkdir -p "$dir"

    # List of events used in the analysis
    local events=(
        GW150914 GW151226 GW170104 GW170608 GW170814 GW170817
        GW190412 GW190521 GW190814
    )

    info "Downloading GWOSC strain data for ${#events[@]} events..."
    for event in "${events[@]}"; do
        local edir="$dir/$event"
        if [[ -d "$edir" ]] && ls "$edir"/*.hdf5 &>/dev/null 2>&1; then
            info "  $event — already present, skipping."
            continue
        fi
        mkdir -p "$edir"
        info "  Downloading $event..."
        # 4 kHz, 4096s segments from GWOSC
        local url="https://gwosc.org/eventapi/json/GWTC-3/"
        # Use gwosc Python package if available, otherwise manual curl
        if python3 -c "import gwosc" 2>/dev/null; then
            python3 -c "
from gwosc.datasets import event_gps
from gwosc.locate import get_event_urls
gps = event_gps('$event')
urls = get_event_urls('$event', sample_rate=4096)
import urllib.request, os
for u in urls[:2]:
    fname = os.path.join('$edir', os.path.basename(u))
    if not os.path.exists(fname):
        urllib.request.urlretrieve(u, fname)
        print(f'  Downloaded: {fname}')
" 2>/dev/null || warn "  Could not download $event via gwosc Python API"
        else
            warn "  Install 'gwosc' package for automatic download: pip install gwosc"
            warn "  Or download manually from https://gwosc.org/eventapi/json/GWTC/"
        fi
    done
    info "GWOSC download complete."
    echo "  Citation: Abbott et al. (LIGO/Virgo/KAGRA), arXiv:2108.01045"
    echo "  Website:  https://gwosc.org"
}

# ── Main ──────────────────────────────────────────────────────────
main() {
    local target="${1:---all}"

    echo "═══════════════════════════════════════════════════════════"
    echo "  SDGFT External Data Downloader"
    echo "═══════════════════════════════════════════════════════════"
    echo ""

    case "$target" in
        --bao)      download_bao ;;
        --pantheon) download_pantheon ;;
        --sparc)    download_sparc ;;
        --gwosc)    download_gwosc ;;
        --all)
            download_bao
            download_pantheon
            download_sparc
            download_gwosc
            ;;
        *)
            echo "Usage: $0 [--all | --bao | --pantheon | --sparc | --gwosc]"
            exit 1
            ;;
    esac

    echo ""
    info "All requested data downloaded to: $DATA_DIR"
    echo ""
    echo "IMPORTANT: These datasets are provided by their respective authors."
    echo "Please cite the original publications when using them."
}

main "$@"
