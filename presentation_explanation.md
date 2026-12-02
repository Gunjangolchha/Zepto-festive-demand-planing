# Simple explanation for presenting the project

I worked on a festive stock-planning exercise using historical weekly sales data. The main aim was to estimate how much stock may be needed for the coming festive period and compare that estimate with the quantities already committed by suppliers.

First, I used SQL to organise and study the sales data. I paid attention to stock-out weeks because sales can look lower when an item was not available to customers. The plan therefore uses weeks with no stock-outs to estimate the baseline and compares festive and regular periods to understand the change in demand.

After preparing the plan, I used Python as an additional check on selected calculations. The Excel workbook is being completed separately so that the results can also be reviewed through formulas, category totals and summary statistics.

The main finding in the reference results is that planned demand is higher than supplier commitments by 486 units overall. The shortage is concentrated in some categories and five of the eight focus products are below the 80% coverage rule. The suggested top-up for those five products is 2,117 units.

These figures are estimates, not a guarantee of actual sales. The data does not explain every reason why demand may change, so the final order should also consider supplier availability and the team's operational review.
