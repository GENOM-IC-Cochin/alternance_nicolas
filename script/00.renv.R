work_dir <- "~/projects/NGS20-001-chip3"
setwd(work_dir)
# (.packages()) to see loaded libraries
# see all available libraries .libPaths() lapply(.libPaths(), list.files)
## see current library
## see current available packages

library(renv)
renv::init(work_dir)
