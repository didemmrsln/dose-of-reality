# Note: NHANES Product ID Discontinuity and Its Resolution (2016/2017 Break)

## First finding (led to a wrong conclusion)

Product IDs (DSDSUPID) in the 2011-2012, 2013-2014 and 2015-2016 cycles matched
0% against the new product ID column (DSDPID) in DSPI.

## Source / verification

CDC's official NHANES Tutorials page:
"NHANES 1999-2016 cycles are linked by the old ID code (variable DSDSUPID)
and the NHANES 2017-March 2020 cycles is linked by the new ID code
(variable DSDPID)."
https://wwwn.cdc.gov/nchs/nhanes/tutorials/dietaryanalyses.aspx

## The actual fix: the old ID column inside DSPI itself

DSBI documentation (DSBI.htm) states that DSDPID, DSDIID and DSDBID were added to
indicate the updated supplement, ingredient and blend component IDs; the variables
DSDSUPID, DSDINGID and DSDBCID now indicate the old versions.
https://wwwn.cdc.gov/Nchs/Data/Nhanes/Public/1999/DataFiles/DSBI.htm

The DSPI table itself contains both DSDPID and DSDSUPID. Verification: of the
2,242 distinct product IDs in the 2011-2012 cycle, 2,174 (97.0%) matched
successfully through DSPI's DSDSUPID column.

## Scope decision

All 5 cycles (2011-2023) can be joined through DSPI's DSDSUPID/DSDPID columns and
included in both overall-use and ingredient-level overlap/UL analyses.
Implementation: `int_dsqids_all_cycles.sql` (the `dspi_product_id` column).
