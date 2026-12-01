# WaferMind AI — Dataset Download Procedures

**Document:** `docs/dataset-download-procedures.md`
**Date:** December 1, 2026
**Status:** documentation only. No command in this document has been run; nothing was downloaded, created, moved, renamed, extracted or modified.
**Reference:** Project Charter v0.2 (including the November 10, 2026 Section 8 amendment). The Charter is not modified by this document.

**Information labels:** **[Verified]** = read on the source record on December 1, 2026 (or on the date stated); **[Secondary]** = reported by a secondary source; **[Not verified]** = could not be confirmed; **[Assumption]** = needs owner confirmation.

---

## 1. Purpose and scope

This document tells the project owner how to obtain, verify and record the public datasets that the Charter and its later modules depend on, using manual commands. It covers sources, destinations, download and integrity commands, licensing, a synthetic-data policy and open decisions. It does not cover extraction, conversion, inspection of contents, or any modeling.

Preparing these procedures does not authorize starting later phases. Each later module still needs its own mini-charter and exit review (Charter Sections 3 and 9).

## 2. Download and data-handling rules

1. **Manual execution only.** Commands are text for the owner to review and run one at a time.
2. **Direct download, no overwriting.** Each file is downloaded directly into its final `raw/` directory (Section 4); no temporary files, staging folders or intermediate moves are used. Before downloading, confirm that the directory exists and that the expected file does not; never overwrite an existing file and never force a download. After downloading, verify the file (Section 7). If a download is incomplete, corrupted or fails verification, stop and review it manually before any new attempt; no automatic recovery is used. A failed direct download may leave a partial file in the destination. It is never deleted or overwritten automatically: the owner inspects it and, only if it is confirmed incomplete, removes it manually before retrying. The Kaggle CLI names its own archive, so its commands require an empty target directory and never use `--force`.
3. **Raw means immutable.** Files in `raw/` keep their original names and content, are made read-only (`chmod a-w`) only after they have passed integrity verification and their retrieval information has been recorded (Section 7), and stay out of Git.
4. **No extraction** during acquisition. Check archive contents with `unzip -l` and `unzip -t`, which do not extract.
5. **No credentials in this document.** Kaggle authentication is configured by the owner according to Kaggle's own documentation.
6. **Public does not mean free to reuse.** A dataset is used only within its license; unverified licenses are flagged below.
7. **Folder conventions:** `raw/` original downloads; `curated/` validated copies (only when the phase starts); `features/` derived features; `annotations/` labels for image datasets; `manifests/` source, version, license, retrieval date, file names and checksums.
8. **No Reliability directory** and no new module directories are created. Anomaly reuses SECOM; no second SECOM copy is downloaded for it.

## 3. Dataset inventory and phase relevance

| Dataset | Status | Phase / use |
|---|---|---|
| SECOM | **Required now**; already present locally | Quality (v1); Anomaly reuses it |
| WM-811K | Deferred; license unverified, **not authorized** for download or use | Vision, Phase 3 |
| MixedWM38 | Deferred, optional; license unverified, **not authorized** for download or use | Optional Vision extension, after WM-811K |
| Equipment Sensor Data | Candidate only; already present locally | Process-behavior research; **not** an approved Reliability dataset and **not** a confirmed predictive-maintenance dataset |
| PVD AlCu / WTi | Candidate only; v1 already present locally | Possible future Yield input; not an approved Yield dataset |
| Optical / SEM inspection images | **No dataset selected; do not download** | None |

Equipment Sensor Data contains equipment sensor recordings and wafer test response data **[Verified]**. It can support study of process behavior and the relation between equipment readings and wafer quality.

## 4. Dataset destinations

Paths are relative to the repository root.

| Dataset | Destination | Directory status |
|---|---|---|
| SECOM | `data/wafermind-data/secom/raw/` | Existing |
| WM-811K | `data/wafermind-images/wm811k/raw/` | Existing |
| MixedWM38 | `data/wafermind-images/mixedwm38/raw/` | Existing |
| Equipment Sensor Data | `data/wafermind-data/equipment-sensor/raw/` | Existing |
| PVD AlCu / WTi | `data/wafermind-data/pvd/raw/` | Existing |
| Visual Inspection (optical / SEM) | `data/wafermind-images/visual-inspection/raw/` | Existing; reserved, no dataset selected or authorized for download |

**Current local placement.** The owner reports that the files are already in their own raw directories:

- `secom.zip` in `data/wafermind-data/secom/raw/`
- `EquipmentDataFinal.zip` in `data/wafermind-data/equipment-sensor/raw/`
- `X_pvd_AlCu.csv`, `Y_pvd_AlCu.csv`, `X_pvd_WTi.csv` and `Y_pvd_WTi.csv` (PVD v1) in `data/wafermind-data/pvd/raw/`

This document does not move anything. Their presence and exact filenames are not verified here; confirm them with the Section 7 commands before running anything else.

## 5. Manual download instructions

| Dataset | Manual source | Steps |
|---|---|---|
| SECOM | https://archive.ics.uci.edu/dataset/179/secom **[Verified]** | Click "Download"; the file is `secom.zip` |
| WM-811K | https://www.kaggle.com/datasets/qingyi/wm811k-wafer-map (page exists; its content is script-rendered, so files and license could not be read) | Do not download until the license has been checked: sign in, read the license shown on the dataset page, then use "Download" |
| MixedWM38 | https://www.kaggle.com/datasets/co1d7era/mixedtype-wafer-defect-datasets (page exists; owner `co1d7era`, description "Institute of Intelligent Manufacturing, Donghua University") **[Verified]**; files and license not readable | Same as above (license check first) |
| Equipment Sensor Data | https://doi.org/10.5281/zenodo.4322353 (resolves to Zenodo record 4322353) **[Verified]** | "Download" next to `EquipmentDataFinal.zip` |
| PVD v1 | https://zenodo.org/records/16881338 **[Verified]** | "Download" next to each of the four CSV files |

Additional public references, not data sources: the original MixedWM38 repository https://github.com/Junliangwangdhu/WaferMap **[Verified]** (describes the dataset; has no license file) and https://github.com/ALEX8642/wafer-mixed (could not be opened: the fetch was rate-limited; search results suggest a notebook project that uses MixedWM38 rather than a distribution of it **[Not verified]**).

## 6. CLI download commands

Run from the repository root, one command at a time. Each file goes directly into its final `raw/` directory (Section 4). Every command first checks that the directory exists and that the expected file does not (`test -d … && test ! -e …`), so nothing is overwritten and no forced download is used. If a command stops without downloading, a check failed: run `ls -l` on the directory and review it. After each download, run the checks in Section 7. If a download is incomplete, corrupted or fails verification, stop and review it manually before attempting another one. A failed download may leave a partial file at the final path, which is why the existence check blocks a retry: inspect that file and, only if it is confirmed incomplete, remove it manually before retrying. Nothing in this document is executed by the document itself.

### 6.1 SECOM — already present locally; command only if the file is absent

`secom.zip` is reported present in `data/wafermind-data/secom/raw/`. **Do not download another copy** while it exists; verify it with Section 7 instead. If the file is absent:

```bash
test -d data/wafermind-data/secom/raw && test ! -e data/wafermind-data/secom/raw/secom.zip && \
curl -fL --proto '=https' --tlsv1.2 -o data/wafermind-data/secom/raw/secom.zip \
  "https://archive.ics.uci.edu/static/public/179/secom.zip"
```
Expected file: `secom.zip` (about 1.9 MB) **[Verified]**. UCI publishes no checksum. The recovery is complete only when `unzip -t` reports no errors and `unzip -l` lists exactly `secom.data`, `secom_labels.data` and `secom.names` (Section 7). If an existing copy fails these checks, stop and review it manually; do not overwrite it.

### 6.2 WM-811K — 🔴 not authorized: license unverified

Do not run this until the license has been checked (the Charter requires it before Phase 3). The dataset is not authorized for download or use at this point.

```bash
# Kaggle CLI: the owner configures authentication beforehand; no credentials are stored here.
test -d data/wafermind-images/wm811k/raw && test -z "$(ls -A data/wafermind-images/wm811k/raw)" && \
kaggle datasets download -d qingyi/wm811k-wafer-map -p data/wafermind-images/wm811k/raw
```
- The command requires an empty target directory, does not extract (no `--unzip`) and does not use `--force`. Kaggle's behavior when a file already exists is **[Not verified]**, so the command does not rely on it.
- The archive is expected to be named `wm811k-wafer-map.zip` **[Assumption]**; confirm it with `ls -l`, then verify it (Section 7). Kaggle publishes no checksum.
- The Kaggle copy is a mirror. The institutional source is the MIR Lab corpora list (https://mirlab.org/dataSet/public/ **[Verified]** to list "WM-811K (LSWMD)"); the Kaggle copy's authorization is **[Not verified]**.
- Common copies contain a Python pickle (`LSWMD.pkl`, about 2 GB) **[Secondary]**. See Section 7 for safe handling.

### 6.3 MixedWM38 — 🔴 not authorized: license unverified

Same prerequisite as 6.2: do not run until the license has been checked.

```bash
test -d data/wafermind-images/mixedwm38/raw && test -z "$(ls -A data/wafermind-images/mixedwm38/raw)" && \
kaggle datasets download -d co1d7era/mixedtype-wafer-defect-datasets -p data/wafermind-images/mixedwm38/raw
```
- Same safeguards as 6.2.
- Expected archive name `mixedtype-wafer-defect-datasets.zip` **[Assumption]**. The IEEE DataPort record (DOI 10.21227/wmgm-hf24) names an NPZ file `data_mutil_label.npz` **[Verified]**, but that record has no uploaded files. Confirm the real filename before relying on it.
- The Kaggle copy is third-party hosting of the authors' data; whether the authors uploaded it is **[Not verified]**.
- Keep MixedWM38 separate from WM-811K (different directory, different record).

### 6.4 Equipment Sensor Data — already present locally; untouched

`EquipmentDataFinal.zip` is reported present in `data/wafermind-data/equipment-sensor/raw/`. It is not re-downloaded, replaced or modified; verify it with Section 7. The command below applies only if the file is absent:

```bash
test -d data/wafermind-data/equipment-sensor/raw && test ! -e data/wafermind-data/equipment-sensor/raw/EquipmentDataFinal.zip && \
curl -fL --proto '=https' --tlsv1.2 -o data/wafermind-data/equipment-sensor/raw/EquipmentDataFinal.zip \
  "https://zenodo.org/records/4322353/files/EquipmentDataFinal.zip?download=1"
```
The published filename is `EquipmentDataFinal.zip`, matching the local name reported by the owner **[Verified]** (Zenodo record 4322353, v1, published November 20, 2020, 12.6 MB). If an existing copy fails verification, stop and review it manually.

### 6.5 PVD AlCu / WTi **Version 1** — already present locally; untouched

The four v1 CSV files are reported present in `data/wafermind-data/pvd/raw/`. They are not re-downloaded, replaced or modified; verify them with Section 7. Each command below applies only to a file that is absent. All four come from the **v1 record 16881338**.

```bash
test -d data/wafermind-data/pvd/raw && test ! -e data/wafermind-data/pvd/raw/X_pvd_AlCu.csv && \
curl -fL --proto '=https' --tlsv1.2 -o data/wafermind-data/pvd/raw/X_pvd_AlCu.csv "https://zenodo.org/records/16881338/files/X_pvd_AlCu.csv?download=1"

test -d data/wafermind-data/pvd/raw && test ! -e data/wafermind-data/pvd/raw/Y_pvd_AlCu.csv && \
curl -fL --proto '=https' --tlsv1.2 -o data/wafermind-data/pvd/raw/Y_pvd_AlCu.csv "https://zenodo.org/records/16881338/files/Y_pvd_AlCu.csv?download=1"

test -d data/wafermind-data/pvd/raw && test ! -e data/wafermind-data/pvd/raw/X_pvd_WTi.csv && \
curl -fL --proto '=https' --tlsv1.2 -o data/wafermind-data/pvd/raw/X_pvd_WTi.csv "https://zenodo.org/records/16881338/files/X_pvd_WTi.csv?download=1"

test -d data/wafermind-data/pvd/raw && test ! -e data/wafermind-data/pvd/raw/Y_pvd_WTi.csv && \
curl -fL --proto '=https' --tlsv1.2 -o data/wafermind-data/pvd/raw/Y_pvd_WTi.csv "https://zenodo.org/records/16881338/files/Y_pvd_WTi.csv?download=1"
```
If an existing file fails verification, stop and review it manually; do not overwrite it.

**Version control.** A newer version exists: Zenodo record **23442538**, v2, published October 17, 2026 (modified November 7, 2026), CC BY 4.0 **[Verified]**.
- v2 replaces the AlCu data with a single file, `apc_spc_AlCu_inputs_outputs.csv` (15.3 MB, md5 `e62fe8e15a1fa330588ef1b30765c5fa`), combining inputs, outputs and wafer metadata, with descriptive sensor names instead of `Sensor_i`.
- The v2 record lists only that AlCu file; the WTi data "remains unchanged" and exists only in the v1 record.
- v1 and v2 AlCu data **cannot be linked by wafer identifier**, so they must never be mixed.
- **No v2 download command is given.** The project holds v1; replacing it, or storing v2 beside it, requires an explicit project decision (including a version-specific naming rule), so the two versions are never confused.

### 6.6 Optical / SEM inspection images — no dataset selected

No command. Do not download any dataset to `data/wafermind-images/visual-inspection/raw/`. The Charter states that detecting defects in optical or SEM photographs would need a different dataset that has not been selected.

## 7. Integrity verification

Follow this order for every file: confirm the expected filename, test ZIP files with `unzip -t`, calculate the SHA-256, and compare against a published checksum when one exists. Zenodo publishes MD5 values **[Verified]**; UCI publishes none, and none was found for the Kaggle copies.

**Files reported as present.** The owner reports SECOM, Equipment and PVD v1 as present in their final directories (Section 4); this has not been independently verified here. The commands do not assume the files exist: `ls -l` reports a missing file and `md5sum -c` prints `FAILED open or read` for it. A missing file, a `FAILED` result or an archive error means: stop and review it manually (Section 6 shows the command for an absent file; an existing file is never overwritten).

SECOM (no published checksum):
```bash
ls -l data/wafermind-data/secom/raw/secom.zip
unzip -t data/wafermind-data/secom/raw/secom.zip
unzip -l data/wafermind-data/secom/raw/secom.zip
sha256sum data/wafermind-data/secom/raw/secom.zip
```
`unzip -t` must report no errors, and `unzip -l` must list exactly `secom.data`, `secom_labels.data` and `secom.names` with no path containing `..` or a leading `/`.

Equipment Sensor Data (published MD5):
```bash
ls -l data/wafermind-data/equipment-sensor/raw/EquipmentDataFinal.zip
unzip -t data/wafermind-data/equipment-sensor/raw/EquipmentDataFinal.zip
unzip -l data/wafermind-data/equipment-sensor/raw/EquipmentDataFinal.zip
sha256sum data/wafermind-data/equipment-sensor/raw/EquipmentDataFinal.zip
md5sum -c - <<'EOF'
e42942d4cf1771f4e53967d760679c88  data/wafermind-data/equipment-sensor/raw/EquipmentDataFinal.zip
EOF
```
`unzip -t` must report no errors. Inspect the entries listed by `unzip -l` and reject the file if any entry has an absolute path (a leading `/`) or contains `..`. The entries are inspected, not matched against a fixed list.

PVD v1, all four files (published MD5):
```bash
ls -l data/wafermind-data/pvd/raw/
sha256sum data/wafermind-data/pvd/raw/X_pvd_AlCu.csv data/wafermind-data/pvd/raw/Y_pvd_AlCu.csv data/wafermind-data/pvd/raw/X_pvd_WTi.csv data/wafermind-data/pvd/raw/Y_pvd_WTi.csv
md5sum -c - <<'EOF'
9dd4bfc44ffb6a570e519000e07e9fe8  data/wafermind-data/pvd/raw/X_pvd_AlCu.csv
99b845acd32ae57060e194e407c08f19  data/wafermind-data/pvd/raw/Y_pvd_AlCu.csv
cfc27ea3bdf780bcdf6dfdc5711836c1  data/wafermind-data/pvd/raw/X_pvd_WTi.csv
ab6a3b425d18d6f88f0466a7c40b340a  data/wafermind-data/pvd/raw/Y_pvd_WTi.csv
EOF
```
Each MD5 line must print `OK`. The MD5 values are those published on the Equipment and PVD v1 records **[Verified]**.

**Any other ZIP archive (for example, a future Kaggle download):**
```bash
ls -l <archive>.zip          # confirm the expected filename and size
file <archive>.zip           # expect: Zip archive data
unzip -t <archive>.zip       # integrity test; does not extract
unzip -l <archive>.zip       # list entries; reject any path with ".." or a leading "/"
sha256sum <archive>.zip      # record as the project's reference checksum
```

**Recording.** After a file passes verification, record its file name, source URL, record version, license, retrieval date, byte size, published checksum (if any) and SHA-256 in `docs/experiment-log.md`, as Charter Section 8 requires. The `data/wafermind-data/manifests/` folder follows the folder convention in Section 2; its format is not defined here.

**Git exclusion.**
```bash
git check-ignore -v <path-to-file>             # must print the ignoring rule
git ls-files --error-unmatch <path-to-file>    # must FAIL (file is not tracked)
```

**Making the originals read-only.** Apply `chmod a-w <file>` only after the file has passed the checks above and its retrieval information has been recorded (see "Recording"). Never make a file read-only before then.

**Safe handling of serialized files**
- **Pickle (WM-811K):** never call `pickle.load`, `pandas.read_pickle` or `joblib.load` on an untrusted copy. Verify the archive before opening it. A pickle can be disassembled without executing it with `python -m pickletools <file>` (on a copy). The conversion to a safe format described in the Charter is a later Vision-phase task, to be done once, from a trusted copy.
- **NPZ (MixedWM38):** load only with `numpy.load(..., allow_pickle=False)`; treat an error as a stop signal.
- **ZIP:** list before extracting; reject traversal paths.

## 8. License and attribution

| Dataset | License | Attribution |
|---|---|---|
| SECOM | CC BY 4.0 **[Verified]** | McCann, M. & Johnston, A. (2008). SECOM. UCI Machine Learning Repository. https://doi.org/10.24432/C54305 |
| Equipment Sensor Data | CC BY 4.0 **[Verified]** | Pleschberger, Zernig & Kaestner (KAI; Infineon). Equipment Sensor Data from Semiconductor Frontend Production. Zenodo, https://doi.org/10.5281/zenodo.4322353 |
| PVD v1 | CC BY 4.0 **[Verified]** | Mević, Laber & Krivić. Zenodo, https://doi.org/10.5281/zenodo.16881338; also cite Mević, Laber & Krivić (2025), ECAI 2025, https://doi.org/10.3233/FAIA251482 |
| PVD v2 | CC BY 4.0 **[Verified]** | Zenodo, https://doi.org/10.5281/zenodo.23442538; same paper |
| WM-811K | **Not verified**; the Charter requires confirmation before Phase 3 | Wu, Jang & Chen (2015), IEEE TSM, https://doi.org/10.1109/TSM.2014.2364237. Not claimed as approved |
| MixedWM38 | **Not verified**; the original repository has no license file | Paper DOI https://doi.org/10.1109/TSM.2020.3020985 |

CC BY 4.0 requires credit, a link to the license and an indication of any changes. The anonymization notes in the PVD record (values in arbitrary units) must be kept in mind when citing results.

## 9. Synthetic-data policy

- **MixedWM38** already includes GAN-generated wafer maps (stated by its authors **[Verified]**); it is an existing dataset, not something to regenerate. Keep it separate from WM-811K and report results on it separately.
- **SECOM** stays the real benchmark for Quality. Do not generate synthetic SECOM records to replace or augment the final evaluation data.
- **Equipment and PVD** may use small synthetic samples for software tests, pipeline validation and demonstrations only.
- Synthetic records must never be presented as real industrial measurements and must never be mixed with real records for final model evaluation.
- No synthetic dataset is created by this task.

## 10. Deferred datasets and unresolved decisions

1. **WM-811K and MixedWM38:** licenses, exact filenames and checksums are unconfirmed; Kaggle pages could not be read (script-rendered). License verification is a prerequisite: neither dataset is authorized for download or use until the owner has read the license on each Kaggle page and confirmed it permits the project's use.
2. **Kaggle archive names** are assumptions until the first run.
3. **Equipment Sensor Data:** the record says the data was "generated in accordance with the semiconductor industry", which does not clearly state real production data **[Verified wording]**; confirm provenance before classing it as real. It is not a Reliability dataset.
4. **Local file placement:** the owner reports that the Equipment and PVD v1 files are now in `equipment-sensor/raw/` and `pvd/raw/` (both existing directories). This is not verified here; confirm it with the Section 7 commands.
5. **PVD version:** v1 is held locally; whether to adopt v2, and how to name it, needs an explicit decision. Never mix them.
6. **SECOM feature count:** the Charter says 590; UCI and the introductory paper say 591. Check after extraction in a later task.
7. **SEM / optical inspection:** no dataset is selected; the Charter excludes it.
8. **Reliability and Yield datasets** remain unselected (Charter Phase 4 go/no-go).
9. **Manifest format** for `data/wafermind-data/manifests/` is not defined.
