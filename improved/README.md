# Share of US adults who have ever used ChatGPT: code from the survey file to the printed number

Study: "34% of U.S. adults have used ChatGPT, about double the share in 2023", Olivia Sidoti and Colleen McClain, Pew Research Center,
25 June 2025. The survey house publishes the table of results (the topline) and, behind a free account, the survey file. We found no code.

**Run on the survey file on 23 December 2026: 33.82 percent, printed 34.** What was done and how it was checked: [../IMPROVEMENT-REPORT.md](../IMPROVEMENT-REPORT.md).

## What is here
- `code/share.R`: reads the Wave 164 file (.zip or .sav) and computes the weighted share of Form 1 who answer yes to
  the question on ever having used ChatGPT (GPTUSE). It also computes the 20 other printed shares of the topline's 2025 column and the 58 percent of adults under 30.
- `test/run_test.R`: makes small files with known shares, marked as made up, and checks the script on them. `test/RESULT.txt` holds passed or failed only.
- `out/choices.tsv`: each choice the study does not settle.
- `out/table.tsv` and `out/checks.txt`: the results.
- `inputs/`: the place for the survey file, which is not in this repository. `inputs/SOURCES.tsv` says which file was used.

## The data
American Trends Panel Wave 164, 24 February to 2 March 2025, https://www.pewresearch.org/dataset/american-trends-panel-wave-164/
Create a free Pew Research Center account, accept the terms of use, and press "Download Dataset".

## How to run
R 4.4.0 with the package haven 2.5.4, from this folder:

    Rscript code/share.R inputs/<the zip or .sav file> out
    Rscript test/run_test.R

The columns are looked for by the questionnaire's names, alone or with the suffix `_W164`. When a name is not found the script stops and lists
similar names. The weight and the form flag can then be given: `weight=NAME form=NAME`.
The verdict in `out/checks.txt` looks at the main number only. With the file's second weight it would also pass: see section 4 of the report.
Results: `out/table.tsv` (computed beside printed) and `out/checks.txt` (the verdict).

“Pew Research Center bears no responsibility for the analyses or interpretations of the data presented here. The opinions expressed herein, including any implications for policy, are those of the author and not of Pew Research Center.”
