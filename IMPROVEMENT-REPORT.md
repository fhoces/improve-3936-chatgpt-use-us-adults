# Improvement report: 34% of U.S. adults have used ChatGPT, about double the share in 2023

| | |
|---|---|
| Study | 34% of U.S. adults have used ChatGPT, about double the share in 2023 |
| Authors | Olivia Sidoti and Colleen McClain, Pew Research Center, 2025 |
| Version used | Short read of 25 June 2025, https://www.pewresearch.org/short-reads/2025/06/25/34-of-us-adults-have-used-chatgpt-about-double-the-share-in-2023/, with its topline |
| Census score before | 4 of 7: code not published; the survey house publishes the table of results and, behind a free account, the survey file |
| Census score after | 6 of 7: the calculation runs on the survey file and gives the published number; marks "our code", "the survey house's weights as shipped" |
| Date | 23 December 2026 |
| Done by | Claude Opus 5.6, under the census project's improvement protocol |
| Cost | 2.85 dollars at API list prices: 1.62 for the searches, the code and its checks and 1.23 for the second check and this repository |

## 1. Summary
Pew Research Center publishes the survey file and the table of results, and we found no code. This improvement adds a script that computes the number from the file: 33.82 percent of US adults have used ChatGPT, against the printed 34, on the printed number of people (2,542). The new score means that the calculation runs from the survey answers and gives the published number, with the survey house's own weights.

## 2. What the authors published
The article, the table of results (the topline), the questionnaire, the method statement and, behind a free account, the survey file. The download holds the data in two formats, a readme, a codebook, the questionnaire and two method statements, and no code. Searched on 23 December 2026: DataCite, which covers Harvard Dataverse, openICPSR, Zenodo and Dryad (nothing); GitHub, with the survey house's own account (nothing for this analysis); one web search (nothing). OSF, Hugging Face and Zenodo were searched on 22 December 2026 (nothing related).

## 3. What was improved
One script, `code/share.R`, written from the questionnaire and the table of results. It reads the file, keeps the half of the sample that got the question (Form 1), checks that the codes and the order of the questions are as in the questionnaire, and computes the weighted share of people who said yes. People who had heard nothing of ChatGPT were not asked. They count in the base, as in the published table. The script also computes 21 other shares printed for 2025.

## 4. How it was checked
| | Published | Here |
|---|---|---|
| US adults who have ever used ChatGPT, percent | 34 | 33.82 |
| Number of people behind it | 2,542 | 2,542 |
| Adults under 30 who have used it, percent | 58 | 57.87 |

- **The main number matches** under the rule set before the file was available: the share rounds to the printed 34, on the printed number of people.
- All 22 printed shares that the script computes agree: 21 in the 2025 column of the table of results, and the 58 percent of the article. Six of the 22 are printed only as an asterisk, below half a percent. The four printed numbers of people agree (5,123, 2,542, 2,581 and 1,551). `out/checks.txt` counts five, because 2,581 is the base of two items.
- The rule catches some wrong calculations. Without the weights the share is 36.47 percent. Among only the people who were asked it is 42.49. Without the people who gave no answer it is 33.93, which rounds to 34, but on 2,533 people.
- The rule does not catch the wrong weight. The file holds a second weight, made for the questions on social media. With it the share is 33.84 percent of the same 2,542 people, and the rule passes. The choice between the two rests on the readme. The other printed shares support it: 22 of 22 agree with the weight used here, and 15 of 22 with the other one.
- The script passed 19 of 19 tests on made-up files.
- A second agent computed the shares again in Python, from the other copy of the data in the download and before reading the script: 33.82 percent, and the same 22 of 22. It also computed seven shares by age and education that the article prints and the script does not (41, 25 and 10; 51, 52, 33 and 18). All seven agree.

## 5. What it does not do
It does not build the weights. The survey house describes them in words and ships them ready-made in the file, which is why the score is 6 and not 7. It gives no margins of error, and it does not check the survey itself. The shares of earlier years come from other surveys and are not computed, so the doubling since 2023 is not checked. The public file may differ a little from the one behind the article: its readme says that some values of a few respondents were exchanged to protect their privacy.

## 6. Choices the paper does not state
The base (everybody in Form 1, with those who had heard nothing of ChatGPT or gave no answer) is printed in the table of results. The weight was open before the file was read: the readme in the download names `WEIGHT_W164` as the one used for all reports of the survey house, and a second one, for questions on social media, which is not used here. All choices are in `out/choices.tsv`.

## 7. How to get the data
American Trends Panel Wave 164, 24 February to 2 March 2025: https://www.pewresearch.org/dataset/american-trends-panel-wave-164/. It needs a free Pew Research Center account and acceptance of the terms of use. The file used is `W164_Mar25.zip`, downloaded on 23 December 2026 (3,664,587 bytes; `inputs/SOURCES.tsv` has its checksum). The general terms of the website (https://www.pewresearch.org/about/terms-and-conditions/, section 13) say that files of the American Trends Panel have terms of their own. We did not find those terms. The repository therefore holds no data, only shares and numbers of people computed from the file. The general terms ask users of the other survey files to add the sentence below, and we add it here too.

“Pew Research Center bears no responsibility for the analyses or interpretations of the data presented here. The opinions expressed herein, including any implications for policy, are those of the author and not of Pew Research Center.”

## 8. How to run it
R 4.4.0 with the package haven 2.5.4, from the folder `improved/`:

    Rscript code/share.R inputs/W164_Mar25.zip out
    Rscript test/run_test.R

The first line needs the download. The second needs no data.

## 9. Files
There is no `original/` folder. In `improved/`: `code/share.R`; `out/table.tsv`, each computed share, with and without the weights, beside the printed one; `out/checks.txt`, the result against the rule; `out/choices.tsv`; `test/`, the test and its result; `inputs/SOURCES.tsv`, where the survey file comes from.
