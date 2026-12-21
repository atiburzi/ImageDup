# ImageDup

**Find visually similar images on Windows, compare them, and decide which copies to keep.**

ImageDup compares image content to find resized copies, recompressions, and close variants. It groups matches, suggests a reference based on technical quality, and lets you review your selections before moving any files. Scans run locally.

<p align="center">
  <img src="Art/main.png" alt="ImageDup main window showing grouped matches, quality scores, and image previews" width="960"><br>
  <em>The main window: similar-image groups, quality scores, and side-by-side previews.</em>
</p>

<p align="center">
  <img alt="Platform: Windows" src="https://img.shields.io/badge/PLATFORM-WINDOWS-0088CC?style=for-the-badge&amp;labelColor=555555">
  <img alt="Language: Delphi" src="https://img.shields.io/badge/LANGUAGE-DELPHI-E02030?style=for-the-badge&amp;labelColor=555555">
  <img alt="UI: VCL" src="https://img.shields.io/badge/UI-VCL-555555?style=for-the-badge&amp;labelColor=444444">
</p>
<p align="center">
  <a href="LICENSE"><img alt="License: MPL 2.0" src="https://img.shields.io/badge/LICENSE-MPL%202.0-F5A000?style=for-the-badge&amp;labelColor=555555"></a>
</p>
<p align="center">
  <a href="https://github.com/atiburzi/ImageDup/archive/refs/heads/main.zip"><img alt="Download source ZIP" src="https://img.shields.io/badge/SOURCE%20CODE-ZIP-1684C1?style=for-the-badge&amp;labelColor=555555"></a>
  <a href="https://github.com/atiburzi/ImageDup/issues"><img alt="Issues welcome" src="https://img.shields.io/badge/ISSUES-WELCOME-00A669?style=for-the-badge&amp;labelColor=555555"></a>
  <a href="https://github.com/atiburzi/ImageDup/pulls"><img alt="Pull requests welcome" src="https://img.shields.io/badge/PRs-WELCOME-8B43DC?style=for-the-badge&amp;labelColor=555555"></a>
</p>

Each session has its own folders, scan settings, results, and selections. You can keep several sessions open at once; the theme and worker-thread count are shared across the application.

## Download for Windows

[**Download ImageDup.exe (64-bit Windows)**](https://raw.githubusercontent.com/atiburzi/ImageDup/8236c87d57ab48f5d048c8ca86131f8abd828834/Bin/ImageDup.exe)

Save the executable to a folder and run it. No installer is required. **The public build is English-only for now; no language files are needed or included.** The source ZIP is for building the project, not the Windows download.

## Contents

1. [Features and usage](#features-and-usage)
2. [Selections and file operations](#selections-and-file-operations)
3. [IDUP sessions and export](#idup-sessions-and-export)
4. [Formats and decoding](#formats-and-decoding)
5. [Similarity, identity, and quality](#similarity-identity-and-quality)
6. [Comparison pipeline](#comparison-pipeline)
7. [Pixel preparation](#pixel-preparation)
8. [DCT theory](#dct-theory)
9. [ImageDup's perceptual hash](#imagedups-perceptual-hash)
10. [RGB and structural verification](#rgb-and-structural-verification)
11. [Matching quality setting](#matching-quality-setting)
12. [Grouping](#grouping)
13. [Quality ranking](#quality-ranking)
14. [Threads and performance](#threads-and-performance)
15. [Project structure and building](#project-structure-and-building)
16. [Limitations, diagnostics, and validation](#limitations-diagnostics-and-validation)
17. [Contributing](#contributing)
18. [License](#license)

## Features and usage

Use ImageDup to consolidate folders from several devices, compare edits and exports, or review different versions of the same photo before archiving them.

The workflow is designed to answer three practical questions:

1. **Which files show the same or sufficiently similar image?**
2. **Which version is the strongest candidate to keep?**
3. **What should happen to the remaining copies?**

Scanning and analysis run locally on the Windows PC. Results remain under the user's control: finding a match never deletes or moves a file, and every automatic selection remains visible for review before a file operation is started.

### What ImageDup brings to an image collection

| Capability | Benefit |
|---|---|
| **Content-aware matching** | Finds visually related images even when their names, dimensions, metadata, or compression differ. |
| **Duplicate groups instead of isolated pairs** | Presents every compatible version together, making large collections easier to understand. |
| **Quality-guided ranking** | Evaluates resolution, effective sharpness, artifacts, noise, tonal information, color mode, bit depth, ICC metadata, and other signals to help identify the best reference. |
| **Side-by-side visual review** | Builds a responsive preview gallery for the selected group and exposes the comparison details needed to make the final call. |
| **Flexible reference rules** | Can nominate a reference by quality, resolution, file size, or date, in either direction, or accept a file chosen directly by the user. |
| **Controlled batch selection** | Selects files relative to the reference or by folder relationship, while keeping checkboxes visible and ensuring that a group can retain at least one file. |
| **Safer cleanup choices** | Sends selected files to the Windows Recycle Bin or moves them to another folder while preserving their directory structure. |
| **Reusable work sessions** | Saves criteria, groups, references, and selections in an `.idup` document, then restores them without repeating the scan. |
| **Session revalidation** | Rechecks every stored path on demand and removes entries for files that no longer exist. |
| **Multiple independent sessions** | Uses an MDI workspace so different archives, criteria, and result sets can stay open at the same time. |
| **Portable reporting** | Exports the result tree to `.xlsx` without requiring Microsoft Excel. |

### From folders to a reviewed result

1. Choose **New session** in the main window.
2. Add one or more folders. The modern folder picker supports multiple selections, and every selected path is shown explicitly in the session.
3. Open the session **Options** if you need to change the criteria. Start at matching quality **8**; lower it to find more variants, or raise it if too many unrelated images match. Use the main-window **Settings** command to choose the application theme and worker-thread count.
4. Select **Start search**. ImageDup enumerates the supported files, decodes and analyzes them on worker threads, and adds groups to the tree as results become available.
5. Select a group to compare its members side by side. Open a preview for full-screen review and press **Space** to mark or unmark the current file.
6. Confirm or change the reference, then apply a selection rule and inspect the resulting checkboxes.
7. Use **Show single-file groups** when the complete image inventory is useful, or hide them to focus on duplicates.
8. Save the `.idup` session, export an Excel report, move the selected files, or send them to the Recycle Bin. **Revalidate files** removes stale entries after files have been changed outside ImageDup.

A search becomes available after at least one folder is specified. Paths are validated when scanning starts, and commands are enabled only when they make sense for the current session state.

### Tune sessions and the application

Every session keeps its own matching criteria, allowing a strict archival review and a broader discovery scan to coexist in the same application. Worker count and visual theme belong to the application and are restored for the current Windows user.

| Setting | Scope | Range / initial value | Practical effect |
|---|---|---|---|
| Matching quality index | Session | 0–10; initially 8 | Controls the complete perceptual profile: DCT distance, RGB error, mean SSIM, weakest-block SSIM, and local RGB error. Higher values demand a closer match; lower values explore broader similarities. |
| Include subfolders | Session | Initially enabled | Extends the scan through the complete directory tree below every selected root. |
| Show single-file groups | Session view | Initially disabled | Filters the result tree without discarding data. Every scan and saved session retains single-file groups. |
| Number of processing threads | Application | 1–64; initially 3 | Sets the number of workers used by every subsequently started scan. The best value depends on storage speed, processor capacity, memory, and the number of concurrent sessions. |
| Visual theme | Application | Bundled VCL styles | Applies the selected appearance to the main window and open sessions and restores it at the next startup. |

Changed scan settings take effect on the next scan; they do not silently rebuild results that are already being reviewed. The matching quality index adjusts the DCT, RGB, and structural thresholds together. All checks remain active at every level, but level 0 is deliberately broad while level 10 is intended for very close renderings.

### Review groups with the evidence in view

The result tree keeps the essential facts beside each file: selection state, full path, pixel dimensions, file size, modification date and time, and technical quality score. Relationship icons immediately distinguish the group reference, files classified as identical to that reference, and visually similar files that still differ from it.

- Members start in descending quality order, placing the strongest reference candidate first.
- Clicking **File / group** alternates the order of all groups by member count.
- Clicking another column sorts the members inside each group by that property.
- **Shift + Up/Down** or **Shift + mouse wheel** moves directly between groups during a review.
- The preview gallery automatically chooses a layout and image size suited to the number of members and the available window area.
- Each preview dedicates the complete card area to the photo. The same reference, identical, or similar icon used by the result tree is overlaid in the rendered photo's upper-left corner, preserving its transparency; detailed file information remains available in the result tree and the focused full-size viewer.
- The status bar reports scan progress, totals, errors, and both the number and combined size of selected files.
- Read failures are collected separately, allowing the scan to continue while preserving useful diagnostics.

Reference and selection commands cover both fast cleanup and careful curation. A reference can be chosen by highest or lowest quality, resolution, file size, or date. Selection rules can mark every member except the reference, only members identical to it, or only members that differ. Folder-aware rules can also target matching paths across other groups.

### Inspect detail at native size

Clicking a preview opens a focused viewer on the session's monitor. If the image fits, it is displayed immediately at its native pixel dimensions. A larger image initially fits within the screen; a second click switches to native size, where dragging reveals portions outside the viewport. The magnifying-glass cursor shows when that closer view is available.

Use **Left/Right Arrow** or the mouse wheel to move through the current group. Hold **Shift** with the same controls to move to the previous or next group. Image and group navigation both stop at their first and last available entries instead of wrapping around. A rounded 50%-transparent black overlay in the upper-left corner permanently shows the visible group number, the image's `x of n` position, and its reference/identical/similar classification in the header, followed by the three information rows shared with the session preview. Long file names are wrapped and the overlay expands vertically so the final information row remains visible. Press **Space** to toggle the current file's selection; a brief **Selected** or **Not selected** confirmation appears at the bottom center, while the tree checkbox and status totals are updated immediately. Right click, **Esc**, or a click outside the image closes the viewer. Clicking an image already shown at native size closes it as well, while a drag is correctly treated as panning rather than a closing click. Double-clicking a file row opens the same viewer.

The context menu keeps related actions close to the image being reviewed: set it as the reference, reveal it in Windows File Explorer, apply folder-based selections, or create a new session rooted in its folder. The new session is prepared for inspection but does not start scanning without an explicit command.

## Selections and file operations

### Reference choice

Within each group, the reference can be chosen by highest/lowest quality, highest/lowest resolution (width×height), largest/smallest file size, or newest/oldest modification time.

The context menu also allows the current file to be set directly as reference.

### Selection rules

The main automatic rules select, across all groups:

- every member except the reference;
- members identical to the reference;
- members different from the reference.

These replace earlier selections and exclude the reference.

Folder-based context actions select files **in other groups** from the same directory or from different directories. They compare normalized exact directories rather than recursively testing descendants. They also clear earlier selections and may select references in other groups.

**Keep at least one file unselected in each group** operates on current checkboxes: if every member is checked, it unchecks the reference. **Clear all selections** clears every checkbox.

Checking a file does not itself move or delete it.

### Recycle Bin

**Move to Recycle Bin** requires confirmation and uses IFileOperation. A progress sink checks the recycling path and refuses permanent deletion if the Recycle Bin is unavailable.

Files that fail to move are reported and remain in the results. The operation is not one transaction across all files: some may succeed while others fail.

### Moving to a folder

The **Move to a folder...** dropdown command preserves structure relative to the common root of search folders:

~~~text
Search folders: D:\Photos\2023 and D:\Photos\2024
Common root:    D:\Photos
Source file:    D:\Photos\2024\Trip\photo.jpg
Destination:    E:\Archive
Result:         E:\Archive\2024\Trip\photo.jpg
~~~

If no common root exists, each file's volume root is used, with a directory derived from the volume/server to keep origins separate.

Directories are created as needed. An existing destination file is reported as an error and is not automatically overwritten. Moved paths are updated in the session.

## IDUP sessions and export

### The .idup document

An IDUP file is **UTF-8 JSON** with format identifier ImageDupSession and version 1. It does not archive image data.

An illustrative empty session:

~~~json
{
  "format": "ImageDupSession",
  "version": 1,
  "scannedFiles": 0,
  "criteria": {
    "paths": ["D:\\Photos"],
    "recursive": true,
    "includeSingletons": true,
    "showSingletonGroups": false,
    "quality": 8,
    "pixelError": 0.08
  },
  "selectedFiles": [],
  "groups": []
}
~~~

For each member, it stores path, dimensions, DPI, bytes, modification time, quality metrics, score, identity class, reference status, and comparison metrics.

**scannedFiles** restores the processed-file count. It may include files whose decoding was attempted but failed; it is not merely the number of members in displayed groups.

Every new scan retains all successfully decoded files, including groups with one member. `showSingletonGroups` records whether those groups are visible in the result tree. `includeSingletons` remains `true` in newly written files for compatibility with earlier releases.

Compatibility behavior:

- If showSingletonGroups is missing, the legacy includeSingletons value supplies its initial visibility.
- A legacy threadCount field is accepted and ignored; worker count is now an application setting.
- If quality is missing, an older distance value is converted.
- Several later metadata fields have default values.
- qualityScore is saved, but group ranking is recalculated on load.

pixelError remains in the file format for compatibility and records the global RGB limit derived from the saved quality level. New scans recalculate the complete threshold profile from `quality`.

Pixels, previews, and full DCT signatures are not saved. Images remain external. Moving or deleting them outside the application can make previews unavailable and leave stored information out of date. Loading a session does not automatically touch every path; use **Revalidate files** to remove entries whose files no longer exist. Local paths are stored in plain text.

### Documents and closing

The Main window manages New, Load, Save, Save as, About, and child-window layout. Its **Session** menu mirrors the active session toolbar, including scanning, reference and selection rules, file operations, options, export, revalidation, and the single-file-group filter. The first child window is maximized.

Changes to a session trigger a save prompt when it closes. Closing the Main window coordinates sessions, cancellation, and operations still in progress.

One or more documents can be provided at startup:

~~~text
ImageDup.exe "D:\Sessions\Archive.idup" "D:\Sessions\Trips.idup"
~~~

This opens the GUI and the specified documents. There is no headless scan CLI.

### Excel

Export creates an **.xlsx** file using Open XML and ZIP. Generating it does not require Microsoft Excel or use Excel COM automation.

| Column | Meaning |
|---|---|
| Group | Group |
| File | Full path |
| Filename | File name |
| File path | Directory |
| Pixels | Width and height |
| Bytes | File size |
| Date and time | Modification time |
| Quality | Technical score |
| Selected | Checkbox state |
| Relationship | Reference, identical, or different from reference |

Export includes session results, not just checked files. It does not embed images or replace the .idup document.

## Formats and decoding

The extension filter is centralized in **IsSupportedImageFile** in [ImageDup.Core.pas](Source/ImageDup.Core.pas).

| Format | Extensions |
|---|---|
| JPEG | .jpg, .jpeg |
| PNG | .png |
| Windows Bitmap | .bmp |
| GIF | .gif |
| TIFF | .tif, .tiff |
| WebP | .webp |
| HEIC / HEIF | .heic, .heif |

Extension matching is case insensitive. An accepted extension does not guarantee that every internal variant of the format can be decoded.

Reading uses **Windows Imaging Component (WIC)**:

1. Create a WIC factory in the reading thread.
2. Open the decoder selected by Windows.
3. Read frame zero.
4. Convert it to BGRA with 8 bits per channel.
5. Analyze it or construct a preview bitmap.

Comparison and preview share **LoadImagePixels**. The enlarged viewer uses the image already loaded for the preview.

Microsoft supplies GIF and TIFF WIC decoders. WebP and HEIF may require installed Windows extensions; HEIC may also require HEVC components. Availability and supported variants depend on the computer and on the decoders available to the Win32 or Win64 process. See [Microsoft's WIC codec documentation](https://learn.microsoft.com/en-us/windows/win32/wic/native-wic-codecs).

**Animated and multipage files:** only frame zero is used. ImageDup does not compare every TIFF page, the entire GIF/WebP animation, or every image in a HEIF container. Files that differ in later frames can therefore compare as equal.

Unreadable files appear in the error details. A missing WIC decoder has a dedicated message; other read errors are recorded without necessarily ending the whole scan.

## Similarity, identity, and quality

| Concept | Question answered | Criterion |
|---|---|---|
| Perceptual similarity | Are the images sufficiently similar? | DCT hash, RGB error, and structure. |
| ImageDup identity | Do their reduced representations match? | Zero hash distance and nearly zero RGB error at 64×64. |
| Technical quality | Which version should be preferred within a group? | Weighted metrics and metadata. |

Names, dates, file sizes, and DPI do not determine whether two images are similar. Original pixel dimensions are used for resampling but need not match. ImageDup does not calculate a cryptographic file hash to establish byte-for-byte identity.

### Meaning of “identical”

Members are assigned to the same identity class when:

~~~text
Distance = 0 AND RGBError <= 1e-12
~~~

RGBError is measured on the 64×64 RGB representation composited over white. Because it is computed from differences between byte values, this tolerance is, in practice, equality of that reduced representation.

It does not guarantee equal file bytes, metadata, original-resolution pixels, transparency, later frames, or details lost during downsampling. **ExactClass** identifies a class within a group; it is not a global file checksum.

### Meaning of “quality”

A score of 90 does not mean “90% faithful to the original”: the original is unknown. The ranking is heuristic and partly relative to the members of the same group.

**Matching quality index** and **QualityScore** are separate: the former sets comparison selectivity; the latter orders files that have already been grouped.

## Comparison pipeline

~~~mermaid
flowchart TD
    A[File accepted by extension filter] --> B[WIC: frame zero in BGRA]
    B --> C[Composite alpha over white]
    C --> D[Area resampling to 64 x 64]
    D --> E[Detail RGB and grayscale]
    D --> F[Average 2 x 2: RGB 32 x 32]
    F --> G[Grayscale 32 x 32]
    G --> H[DCT: 8 x 8 low frequencies]
    H --> I[Exclude DC and threshold by median: 63 bits]
    I --> J[Hamming filter]
    J --> K[RGB RMSE filter at 32 x 32]
    F --> K
    K --> L[RGB RMSE and block SSIM at 64 x 64]
    E --> L
    L --> M[Check against every group member]
~~~

The main routines are:

- **LoadSignature:** decoding, signature construction, and technical metrics;
- **SignatureFromBGRA:** area resampling;
- **FinishSignature:** reduction to 32×32 and DCT hash;
- **CompareSignatures:** ordered pairwise filters;
- **StructuralMetrics:** RGB error and structural similarity;
- **TGroupBuilder.Add:** group assignment.

## Pixel preparation

ImageDup compares reduced copies of the decoded image. It composites transparency over white, averages pixels into a **64×64** grid, and averages each 2×2 block to produce the **32×32** version. The 64×64 version preserves more detail for the final RGB and structural checks; the smaller version makes the first comparisons faster.

**What this means during review:** tiny text and watermarks may disappear at comparison size. Fully transparent pixels compare as white, and the matching grid scales both dimensions to a square without letterboxing. The previews preserve the original proportions. The core does not explicitly linearize sRGB or convert ICC profiles to a common color space.

## DCT theory

The discrete cosine transform (DCT) describes how brightness varies across an image. Low frequencies represent broad patterns such as a bright sky above a dark foreground; high frequencies represent finer detail. ImageDup runs a two-dimensional DCT on the 32×32 grayscale image and keeps the low-frequency corner. This lets resized or moderately recompressed versions retain a similar signature.

The constant term (DC) represents average brightness. ImageDup excludes it from the hash, but brightness still matters in the later RGB and structural checks. See the [SciPy DCT reference](https://docs.scipy.org/doc/scipy/reference/generated/scipy.fft.dct.html) for the mathematical definitions. SciPy is not a dependency.

## ImageDup's perceptual hash

ImageDup keeps the **63** low-frequency coefficients in the 8×8 corner after removing DC. Each coefficient above the median contributes a one-bit. The **Hamming distance** counts how many positions differ between two signatures; a smaller distance means their broad brightness patterns are closer.

A low or even zero distance does not establish identity. Two flat images with different colors can have the same grayscale hash, and no hash can see detail lost during downsampling. ImageDup therefore checks color and structure as well. The design is in the family of [DCT perceptual hashes](https://phash.org/docs/design.html), but ImageDup does not use the pHash library.

## RGB and structural verification

After the hash filter, ImageDup measures average RGB error at 32×32, then checks RGB and luminance structure at 64×64. It divides the larger grid into 64 blocks and computes [SSIM](https://www.cns.nyu.edu/~lcv/ssim/) for each. The mean score captures overall structural similarity; the weakest block and largest local RGB error help catch localized differences.

The implementation uses a single scale and nonoverlapping blocks. Its thresholds are specific to ImageDup, not interchangeable with another SSIM implementation.

### Complete acceptance rule

A pair is accepted only when **all** checks pass. At the initial quality level 8, the conditions are:

| Check | Condition |
|---|---|
| DCT hash | Distance ≤ threshold from Matching quality |
| 32×32 RGB | RMSE ≤ 0.08 |
| 64×64 RGB | RMSE ≤ 0.08 |
| Mean block SSIM | ≥ 0.97 |
| Worst block SSIM | ≥ 0.80 |
| Worst block RGB | RMSE ≤ 0.18 |

The profile is calculated in [ImageDup.Core.pas](Source/ImageDup.Core.pas). Level 8 preserves the thresholds used by earlier releases. Lower and higher levels relax or tighten the RGB and structural limits together with the hash distance.

Checking the worst block prevents a localized difference from being hidden by a good global mean. It cannot recover a detail that vanished during downsampling.

Cheap filters run first. A pair rejected by Hamming distance or 32×32 RGB is not passed to the structural calculation.

## Matching quality setting

Start at **8**, which preserves the previous matching behavior. Try lower values for resized or recompressed variants that did not group, and higher values for a stricter review. All levels still check color and structure. The profiles interpolate between these three reference points:

| q | Maximum DCT distance | Maximum RGB RMSE | Minimum mean SSIM | Minimum worst-block SSIM | Maximum worst-block RGB RMSE |
|---:|---:|---:|---:|---:|---:|
| 0 | 63 | 0.300 | 0.650 | −0.100 | 0.550 |
| 8 | 13 | 0.080 | 0.970 | 0.800 | 0.180 |
| 10 | 0 | 0.025 | 0.995 | 0.950 | 0.060 |

At level 0 the hash filter is nonrestrictive, but the RGB and structural checks still apply. At level 10 hashes must match, but the original files and decoded pixels need not be byte-identical.

There is no calibrated “similarity percentage.” A quantity such as 1−d/63 would be a simple normalization, not the probability that the files are duplicates.

## Grouping

The coordinator compares each new signature with every signature already processed and records accepted pairs. **TGroupBuilder.Add** then tries existing groups in creation order.

An image joins the first group whose **every member** is similar to it, not just the group's reference image. If no group qualifies, a new one is created.

This is a greedy, first-fit procedure with complete checking within each group. It is not complete hierarchical clustering, and it does not merge groups that were created earlier.

### Why transitivity is insufficient

~~~text
A is similar to B
B is similar to C
A is not similar to C
~~~

Connected-component grouping would put A, B, and C together. ImageDup does not: if A and B already share a group, C must pass comparison with both.

Thresholded similarity is not transitive. Checking all members limits similarity chains.

### Input order and reference

The partition depends on file enumeration order because assignment is greedy. Workers run in parallel, but the coordinator consumes their results in the original order. Given the same files, decoders, and enumeration order, changing the thread count does not change insertion order. The application does not globally sort filesystem enumeration.

Singleton groups are always retained internally. **Show single-file groups** controls whether they also appear in the tree. A second member updates the group with the same ID.

**CalculateGroupQuality** orders members by descending quality and selects the first as the reference if none was chosen explicitly. On recalculation, an explicit reference remains in place while that file remains present.

Changing the reference updates displayed relationships and reference-based selections; it does not rerun clustering.

## Quality ranking

**CalculateGroupQuality** in [ImageDup.Groups.pas](Source/ImageDup.Groups.pas) calculates the ranking. **AnalyzePixels** in [ImageDup.Core.pas](Source/ImageDup.Core.pas) produces most of the underlying pixel metrics.

### Actual weights

The original ten criteria total 100 points; their sum is multiplied by 0.85. Color mode contributes the remaining 15 points.

| Criterion | Original weight | Maximum effective weight |
|---|---:|---:|
| Resolution | 24 | 20.40% |
| Sharpness | 24 | 20.40% |
| Absence of block artifacts | 14 | 11.90% |
| Low noise | 10 | 8.50% |
| Color depth | 7 | 5.95% |
| Color profile present | 3 | 2.55% |
| Absence of clipping | 7 | 5.95% |
| Absence of banding | 5 | 4.25% |
| Low upscaling risk | 4 | 3.40% |
| Chroma subsampling | 2 | 1.70% |
| Color mode | Separate | 15.00% |
| **Total** | | **100.00%** |

These weights are in the code and cannot currently be changed in the Options dialog.

### How to read the score

Resolution and sharpness are relative to the other members of the group. Adding or removing a member can change the ranking, and a score in one group is not an absolute measure comparable with another group. The analysis samples pixels to limit the cost on large images.

The table below explains what the score is looking for and where the estimates can be misleading.

### Implemented metrics

| Metric | Calculation | Interpretation limit |
|---|---|---|
| Sharpness | RMS of a four-neighbor Laplacian, divided by 255 | Not exactly Laplacian variance: it does not subtract the Laplacian mean. Texture and noise can increase it. |
| Noise | Mean absolute Laplacian where the gradient is ≤18, divided by 32 | Grain, texture, and actual detail are not perfectly separated. |
| Artifacts | Difference between average jumps at x divisible by 8 and other jumps, divided by 24 | Heuristic for vertical discontinuities; does not measure every compression artifact or ringing. |
| Clipping | Fraction of luminance samples ≤2 or ≥253 | Also counts intentional black and white, including text and backgrounds. |
| Banding | Fraction of small transitions multiplied by scarcity of occupied levels | Does not recover the source's true tonal precision. |
| Upscaling | clamp((fraction of nearly repeated horizontal pixels −0.10)/0.60, 0,1) | Measures repetition; does not prove artificial enlargement. |
| Color mode | max(R,G,B)−min(R,G,B)>8 in at least 1% of samples | Heuristic dependent on content and sampling. |

Some measurements are less reliable on very small images, which may have too few interior pixels to sample.

### Color mode: 15%

If at least 1% of sampled pixels cross the chromatic threshold, the image is classified as color. Otherwise, no more than two occupied luminance levels mean monochrome; the remaining case is grayscale.

| Mode | Factor | Points |
|---|---:|---:|
| Color | 1 | 15 |
| Grayscale | 0.5 | 7.5 |
| Monochrome | 0 | 0 |
| Unknown | 0.5 | 7.5 |

This is an application preference, not a claim that artistic black-and-white photography is intrinsically worse.

### Color metadata

Bit depth is estimated from WIC as bits per pixel divided by channel count, rounded up. This describes what the decoder exposes; indexed formats and unusual channel layouts require caution.

| Estimated depth | Factor |
|---|---:|
| Unknown or ≤0 | 0.70 |
| Up to 8 bits | 0.75 |
| Up to 10 bits | 0.88 |
| Up to 12 bits | 0.94 |
| Above 12 bits | 1.00 |

At least one WIC color context gives ICC factor 1; absence gives 0.8. The code does not measure gamut width or rank sRGB, Adobe RGB, Display P3, and ProPhoto.

Pixel analysis still takes place **after conversion to 8 bits per channel**. Ranking uses source bit-depth metadata but does not analyze every original gradation of a 16-bit image.

For JPEG, the parser reads sampling factors from SOF markers and treats the first component as luminance:

| Subsampling | Factor |
|---|---:|
| 4:4:4 | 1.00 |
| 4:2:2 | 0.80 |
| 4:2:0 | 0.60 |
| Grayscale or not applicable | 0.90 |
| Other | 0.70 |
| Unknown | 0.75 |

The application does not estimate the “JPEG quality” setting of the program that saved the file.

DPI, file size, and modification date do not enter the quality score. They are display information or explicit ways to choose a reference. The same pixels tagged as 72 DPI or 300 DPI have the same digital detail.

## Threads and performance

### What runs in parallel

Each scan creates a **TImageScan** coordinator, the application-wide number of **TSignatureWorker** threads, and a queue synchronized with TMonitor. The value is read when the scan starts, so changing it does not alter scans already running.

Workers read and decode files, construct signatures, and analyze technical quality. The coordinator consumes results in original order, compares signatures, and updates groups.

**Pairwise comparisons and insertion into groups remain serial in the coordinator.** More threads mainly speed up per-file work; they do not remove the growing comparison cost.

The queue limits how far workers can run ahead to max(2, 2×threadCount). This bounds completed results waiting behind a slow file, but not the signatures already retained for later comparisons.

The GUI collects updates via **Drain** using a timer initially set to 200 ms. Workers do not manipulate VCL controls. Cancellation is cooperative: it does not forcibly interrupt a decoder call already underway.

Each session can have its own scan; concurrent sessions multiply worker and memory requirements.

### Complexity

For n successfully decoded images, the potential pair count is:

$$
\frac{n(n-1)}2.
$$

| Images | Potential pairs |
|---:|---:|
| 1,000 | 499,500 |
| 10,000 | 49,995,000 |
| 100,000 | 4,999,950,000 |

Hamming distance is evaluated for considered pairs; later filters run only on pairs that pass earlier checks.

The project currently has no BK-tree, locality-sensitive hash index, approximate-nearest-neighbor search, or GPU comparison. Execution time is not guaranteed to scale well to millions of images.

### Memory

The main signature arrays occupy:

~~~text
DetailRGB  64 * 64 * 3 = 12,288 bytes
DetailGray 64 * 64     =  4,096 bytes
RGB        32 * 32 * 3 =  3,072 bytes
Hash                  =      8 bytes
Base total            = 19,464 bytes
~~~

Metrics, records, strings, lists, and dictionaries add overhead. For 100,000 signatures, this base total alone exceeds 1.8 GiB.

Each worker may also hold a BGRA buffer of 4×width×height bytes, besides decoder allocations. A 24-megapixel image needs about 96 MB for that buffer alone. Previews add full-resolution bitmaps.

The core refuses decoded buffers larger than MaxInt bytes, but memory can run out much sooner. Win64 is preferable for large collections. Choose thread count with available RAM in mind.

### Existing optimizations

- Precomputed cosine table.
- Separable DCT limited to needed frequencies.
- Filters ordered by cost.
- Sampled technical-quality analysis.
- Assembly POPCNT on Win64 when supported by the CPU.
- Portable bit-count fallback that clears the lowest set bit on each iteration.
- Signatures retained in memory for subsequent comparisons.

The DCT and RGB loops are not wholly implemented in assembly language.

## Project structure and building

### Repository layout

| Path | Contents |
|---|---|
| [`Source/`](Source/) | Delphi project, Pascal units, DFM forms, and embedded resources. |
| [`Translations/ImageDup.xlat`](Translations/ImageDup.xlat) | Translation project. |
| [`Assets/icons-v5-soft-blue/`](Assets/icons-v5-soft-blue/) | Application and action icons, including high-resolution PNG sources. |
| [`assets/cursors/`](assets/cursors/) | Custom zoom cursor asset. |
| [`Art/main.png`](Art/main.png) | Application screenshot used above. |
| `Bin/` | Local binary/output directory; not required to read the source. |
| [`LICENSE`](LICENSE) | Mozilla Public License 2.0. |

### Modules

| File | Responsibility |
|---|---|
| [ImageDup.dpr](Source/ImageDup.dpr) | Startup, resources, style, and creation of forms/data module. |
| [ImageDup.FormMain.pas](Source/ImageDup.FormMain.pas) | MDI container, documents, coordinated closing. |
| [ImageDup.FormSettings.pas](Source/ImageDup.FormSettings.pas) | Application settings for appearance and processing threads. |
| [ImageDup.FormSession.pas](Source/ImageDup.FormSession.pas) | Tree, selections, previews, commands, and session state. |
| [ImageDup.Options.pas](Source/ImageDup.Options.pas) | Scan options dialog. |
| [ImageDup.Scan.pas](Source/ImageDup.Scan.pas) | Enumeration, workers, and coordinator. |
| [ImageDup.Core.pas](Source/ImageDup.Core.pas) | WIC, signatures, DCT, RGB, SSIM, and pixel metrics. |
| [ImageDup.Groups.pas](Source/ImageDup.Groups.pas) | Grouping, identity, ranking, and reference. |
| [ImageDup.Session.pas](Source/ImageDup.Session.pas) | JSON session serialization. |
| [ImageDup.Settings.pas](Source/ImageDup.Settings.pas) | Per-user persistence of application-wide settings. |
| [ImageDup.ExcelExport.pas](Source/ImageDup.ExcelExport.pas) | XLSX generation. |
| [ImageDup.Recycle.pas](Source/ImageDup.Recycle.pas) | Recycle Bin operations. |
| [ImageDup.FileMove.pas](Source/ImageDup.FileMove.pas) | Structure-preserving moves. |
| [ImageDup.FormAbout.pas](Source/ImageDup.FormAbout.pas) | About dialog. |
| [ImageDup.Resource.pas](Source/ImageDup.Resource.pas) | Shared ImageCollection and VirtualImageLists. |

Forms and the data module have accompanying DFM files. Actions connect visual controls and menus to application logic.

### Development requirements

- Windows and Delphi 13 with VCL.
- Virtual Treeview units/packages installed for the selected platform and visible to the Delphi IDE.
- WIC decoders for the image formats you intend to scan; WebP and HEIC/HEIF support depends on installed Windows codecs.

Clone the repository and open [`Source/ImageDup.dproj`](Source/ImageDup.dproj) in Delphi. Select **Win32** or **Win64** and build the project in the IDE. The project file and its Pascal/DFM/resources are in `Source/`; icon paths point to `../Assets/`. For Win64, the executable and compiler output are configured in `Bin/` at the repository root; Win32 still uses `Source/Win32/`. For the ready-to-run Windows build, use the [download above](#download-for-windows).

Platform entries generated in the project file do not make this VCL application compatible with Android, macOS, or Linux.

### Resources and styles

The DPR needs both directives:

~~~pascal
{$R *.res}
{$R *.dres}
~~~

[`Source/ImageDup.res`](Source/ImageDup.res) contains the application resources. Delphi also generates a `.dres` file for the VCL styles listed in the project options. The bundled style names are Windows10, Windows10 Blue, Windows10 Dark, Windows10 Green, Windows10 Purple, and Windows10 SlateGray; the Settings dialog displays shorter translated captions.

Startup selects Windows10, then restores the last chosen style from the current user's `Software\ImageDup` registry key. The same key stores the application-wide worker-thread count. If the saved style is unavailable, startup falls back to the default. The internal style name must match a style actually embedded or loaded. For “Style ... not found”, check `Custom_Styles` and both resource directives; a VSF file on disk alone is insufficient.

### Localization

The public download is English-only for now. Translation sources remain available, but compiled language modules are not included. Extracted code strings are `resourcestring` declarations with the **rs** prefix near their use; captions and hints also appear in DFM files. [`Translations/ImageDup.xlat`](Translations/ImageDup.xlat) contains the translation project. Complete localization must account for resourcestrings, DFM properties, and any remaining literal strings in source; the `.xlat` file is not a runtime dependency for the default English build.

## Limitations, diagnostics, and validation

### Comparison features not implemented

- Semantic recognition using neural networks.
- Geometric alignment or searches for rotations and mirror images.
- Robust matching of crops and perspective changes.
- Explicit EXIF Orientation normalization.
- Explicit ICC conversion to a shared color space.
- Comparison of every frame or page.
- Cryptographic or byte-for-byte verification.
- A reliable estimate of natively captured resolution.
- Specialized models that reliably distinguish fine detail, noise, ringing, and banding.

Results also depend on the pixels and metadata exposed by the installed decoder. The core adds no independent normalization for all those aspects.

### Diagnostics

| Symptom | Possible explanation |
|---|---|
| DCT distance zero but images differ | Hash collision; RGB and structure must also be examined. |
| No group even at Matching quality 0 | The broad RGB and SSIM checks still require aligned visual content; crops, rotations, and large layout changes are not normalized. Complete-link grouping also requires a new file to match every member of a group. |
| Tiny watermark not detected | It can disappear during downsampling. |
| Rotated or cropped copy not detected | Geometric alignment is absent. |
| GIFs seem the same but animations differ | Only frame zero is read. |
| TIFFs appear identical but later pages differ | Only the first page is read. |
| WebP/HEIC cannot be read | Decoder missing, unsupported variant, damaged file, or another read error. |
| A larger image ranks lower | Resolution is only one criterion; defects can outweigh it. |
| Score changes after a member is removed | Resolution and sharpness are relative to the group. |
| More threads do not help | Serial comparisons, I/O, or memory may dominate. |
| Previews unavailable after opening an IDUP file | Stored paths may no longer exist. |

The auxiliary **SignatureFromGraphic** routine is not the WIC scan path. In the current source it still indexes vertically through VCL ScanLine in the opposite order. Verify and align it before mixing its signatures with those produced by LoadSignature. The **LoadImagePreview** path uses ScanLine[Y].

This README does not report measured precision or recall on a labeled dataset. Implemented thresholds are not a statistical guarantee against false positives.

### Validation strategy

A repeatable evaluation should separate:

1. **Numerical correctness:** compare the separable DCT with the reference using matching normalization; check excluded DC, the median, and bit order.
2. **Application invariants:** one group per file; every internal pair compatible; same input order produces the same grouping under different thread counts.
3. **Decoding:** vertically asymmetric images to reveal flipping, alpha, animated GIF, multipage TIFF, WebP/HEIC with and without decoders.
4. **Detection quality:** labeled copies, recompressions, resizes, and genuinely different images.
5. **Ranking:** sharp, blurred, noisy, heavily compressed, and artificially enlarged variants.

Useful controlled examples include:

- Uniform image: ideally zero AC coefficients.
- Uniform black versus uniform white: possibly equal hashes but very different RGB.
- Hash distance zero: no implication of file identity.
- Fully transparent pixels: equivalent to white in the current model.
- A~B and B~C, but A not~C: no single group containing all three.
- One unmatched file: retained as a singleton and shown only when the view filter is enabled.
- Older session without showSingletonGroups: visibility follows its legacy includeSingletons setting.

This is a documented strategy, not a claim that all such tests are automated or were run while writing this README.

### Possible future improvements, not implemented

- Verify original bytes or full-resolution pixels before declaring exact identity.
- Explicit EXIF normalization and color management.
- Optional comparison of all frames or pages.
- Signature indexes to reduce pair counts.
- Controlled parallel pair comparison.
- Persistent cache invalidated when a source file changes.
- Quality metrics validated on datasets, with separate profiles for photos, documents, and graphics.
- Reduced-resolution preview decoding, with full decoding only for enlarged viewing.

### References

Implementation details in this README come from the project source. For theory and APIs:

- [SciPy: DCT definitions and normalization](https://docs.scipy.org/doc/scipy/reference/generated/scipy.fft.dct.html).
- [pHash: perceptual-hash design](https://phash.org/docs/design.html).
- [Wang, Bovik, Sheikh, Simoncelli: SSIM and the 2004 publication](https://www.cns.nyu.edu/~lcv/ssim/).
- [Microsoft: WIC codecs](https://learn.microsoft.com/en-us/windows/win32/wic/native-wic-codecs).
- [Microsoft: HEIF codec through WIC](https://learn.microsoft.com/en-us/windows/win32/wic/heif-codec).

SciPy and pHash are theoretical references, not ImageDup runtime dependencies.

## Contributing

Bug reports and pull requests are welcome. For comparison errors, include the image formats, scan options, expected and actual grouping, and a small reproducible set of images you have permission to share. For UI or build problems, include the Delphi version, Windows version, target platform, and exact error message. Please avoid posting private image collections or personal file paths in public issues.

Changes to the perceptual matching or ranking logic should explain the effect on false positives and false negatives. The validation strategy above lists useful regression cases.

## License

ImageDup is distributed under the [Mozilla Public License 2.0](LICENSE). See the license file for its terms.
