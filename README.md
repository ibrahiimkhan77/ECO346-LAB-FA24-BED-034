# ECO346-LAB-FA24-BED-034

DVT Lab Final, Part II. Registration: FA24-BED-034. Focus country: Switzerland. Focus district: Bahawalnagar.

Changes: **W2** (another projection) and **D1** (money from within Pakistan).

* Code: [`code/code.R`](code/code.R). Run from the repository root with `source("code/code.R")`.
* Figures: [`figures/`](figures) (SVG)

\---

## W2: Equal Earth and Robinson

Remittances received (% of GDP), 2023. Antarctica is omitted and gray means no data. Both maps use the same palette and color-scale limits.

!\[World remittances in 2023: Equal Earth and Robinson](figures/w2\_equal\_earth\_vs\_robinson.svg)

|Measure|Equal Earth|Robinson|
|-|-|-|
|Africa's share of area|22.2%|19.2%|
|Europe's share of area|17.1%|20.7%|

Switzerland's area in Robinson relative to Equal Earth: **1.03**

### Prediction and result

I predicted that Switzerland would look larger in Robinson and that Africa's share of area would fall. Both were right: Switzerland is 1.03 times its Equal Earth area, and Africa drops from 22.2% to 19.2%. I had not expected Europe (20.7%) to overtake Africa.
Robinson is a compromise projection that does not preserve area. It enlarges higher latitudes relative to Equal Earth, so Africa's share falls while Europe's rises and overtakes it. The data and colors are unchanged, but visual weight shifts. Chapter 7 idea: area distortion, so choropleths should use equal-area projections.

\---

## D1: Foreign and domestic remittances

Weighted share of households receiving remittances by district, PSLM 2019-20, in five Fisher-Jenks classes. Households with missing values are left out. Gray means not surveyed. A cross marks districts with fewer than 50 households. Projection: Albers equal-area.

!\[Foreign and domestic remittance receipt by district](figures/d1\_foreign\_vs\_domestic.svg)

|Measure|Foreign|Domestic|
|-|-|-|
|Break values (%)|0.00, 2.87, 8.91, 17.23, 26.82, 37.68|0.00, 4.48, 12.87, 27.20, 47.99, 65.09|
|Districts with a share of exactly zero|43|27|
|Bahawalnagar share|0.95%|4.69%|
|Bahawalnagar class|1|2|

### Prediction and result

I predicted that Bahawalnagar's domestic share would be higher than its foreign share and that fewer districts would have a share of exactly zero; both were right, as Bahawalnagar rises from 0.95% to 4.69% and zero-share districts fall from 43 to 27, although it moves up only one class (1 to 2) because the domestic breaks are set higher.
Domestic receipt is more widespread: fewer districts are zero and the maximum is higher. Chapter 7 idea: classification. Fisher-Jenks sets breaks from each variable's own distribution, so the same color means different shares on the two maps. Compare the values, not only the colors.

