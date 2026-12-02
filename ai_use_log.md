# AI Use and Review Log

## Purpose
AI assistance was used to help organise the written explanation for the Zepto festive stock-planning exercise. The calculations and final values should come from the project's SQL queries, Python checks and spreadsheet formulas, not from AI-generated estimates.

## Prompt / instruction used
"Help me write an original, simple decision note for a student project about festive demand planning. Use the supplied project results only. Explain the overall gap, the categories and products that need attention, and the limits of the analysis. Keep the wording natural and easy to explain. Do not copy the wording of the GitHub example, invent reasons for stock shortages, or claim that checks have been completed when they are still pending."

## How AI was used
- Organised the key findings into a short decision note.
- Reworded technical ideas such as stock-out-adjusted demand and coverage probability in simpler language.
- Helped separate measured results from possible explanations.
- Added a limitations section so the report does not present an estimate as a guarantee.

## Checks and corrections
- Kept the overall planned-demand and supplier-commitment figures separate and stated the difference as a shortfall.
- Identified the 80% coverage level as the comparison rule for the focus products.
- Avoided saying that supplier delays, storage problems or promotions caused the gaps, because the supplied data does not establish those causes.
- Described the festive uplift as an estimate based on historical observations, not as a certain prediction.
- Kept the workbook verification status open because the student's Excel workbook is still being completed.

## What still needs manual checking
1. Compare the 20 SKU rows in the student's `sku_plan.csv` export with the SQL output.
2. Check that all 92 focus-week observations intended for the workbook are present and correctly imported.
3. Confirm that the category totals and gaps in the workbook agree with the SQL results.
4. Confirm that the statistical formulas and cover probabilities recalculate correctly in the workbook.
5. Update this log if any figures or wording change after those checks.

## Validation status
**Written draft prepared; final numerical validation is pending the student's completed workbook and own exported files.** No claim is made here that Excel formula validation or full SQL-to-Python-to-Excel reconciliation has already been completed.

## Student review
The student should read the note, confirm that it matches the work actually completed, and be ready to explain the meaning of planned demand, supplier commitment, stock-out incidence and the 80% coverage rule in their own words.
