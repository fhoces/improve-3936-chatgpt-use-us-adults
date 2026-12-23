# Improvement of "34% of U.S. adults have used ChatGPT, about double the share in 2023" (Sidoti and McClain)

Pew Research Center, short read of 25 June 2025.

**What was improved, and how it was checked: see the report, [IMPROVEMENT-REPORT.md](IMPROVEMENT-REPORT.md).**

This repository holds one improvement made by the census of quantitative analyses of AI and the US economy: an R script, written by the census
project from the published questionnaire and table of results, that computes the share of US adults who have used ChatGPT from the survey file.
It gives 33.82 percent, against the printed 34. Everything is in `improved/`. The repository holds none of the authors' materials and no data.
It is not a product of Pew Research Center.

## Where to get the original materials

- **The article**: https://www.pewresearch.org/short-reads/2025/06/25/34-of-us-adults-have-used-chatgpt-about-double-the-share-in-2023/. It links
  to the questionnaire, the table of results (the topline) and the method statement. We found no code. Section 2 of the report lists the places
  searched.
- **The survey file**: American Trends Panel Wave 164, https://www.pewresearch.org/dataset/american-trends-panel-wave-164/. It needs a free Pew
  Research Center account and acceptance of the terms of use.

## Running

R with the package haven. From `improved/`, with the downloaded zip in `inputs/`:

    Rscript code/share.R inputs/W164_Mar25.zip out   # the share, beside the printed one
    Rscript test/run_test.R                          # made-up files, no download needed

Details are in [improved/README.md](improved/README.md).
