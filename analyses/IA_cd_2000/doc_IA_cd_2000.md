# 2000 Iowa Congressional Districts

## Redistricting requirements
In Iowa, districts must:

1. be contiguous
1. have equal populations
1. be constructed only from counties
1. be geographically compact, as defined by two compactness measures:
    1. length-width compactness, which measures the total absolute difference between the length and width of a district, across all districts
    1. perimeter compactness, which measures the total perimeter of all districts
1. not favor any political party, incumbent, or other person or group
1. not augment or dilute the voting strength of a racial or linguistic minority
1. not use addresses of incumbents, political affiliations of registered voters, previous election results, or demographic information not required by the Constitution

### Algorithmic Constraints
We enforce a maximum population deviation of 0.01%, given Iowa's strict historical deviation standards.
We merge VTDs into counties and run the simulation at the county level, which prevents county splits.
For compactness, we increase the `compactness` parameter to 1.1, consistent with the other Iowa decades.

## Data Sources
Data for Iowa comes from the [ALARM Project's update](https://dataverse.harvard.edu/dataset.xhtml?persistentId=doi:10.7910/DVN/ZV5KF3) to [The Record of American Democracy](https://road.hmdc.harvard.edu/).

## Pre-processing Notes
Simulations are conducted using Iowa's 99 counties as the atomic geographic units.

## Simulation Notes
We sample 20,000 districting plans for Iowa across five independent runs of the SMC algorithm and retain 1,000 plans per run, for a final ensemble of 5,000 plans.
As noted above, we set `compactness = 1.1`.
