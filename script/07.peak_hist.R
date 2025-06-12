library(parallel)
library(stringr)
library(ggplot2)

## get the filenames
setwd('workdir/BED')
filenames = list.files('.', pattern = '\\.broadPeak$')
basenames = str_extract(filenames, '.*(?=\\.broadPeak)')

## import the bed to GRanges
ranges = mclapply(filenames, import, format='broadPeak')
names(ranges) = basenames

## read the number of peaks
nb_peak = unlist(lapply(ranges, length))
## gghist and export
df = data.frame(values= nb_peak)
peak_bar = ggplot(df, aes(x = rownames(df), y = values)) +
  geom_bar(stat = "identity") +
  geom_text(aes(label = values), vjust = -0.5) +  
  labs(x = "Sample", y = "Number of Peaks", title = "Number of Peaks Per Sample") +
  theme_bw()
ggsave('nb_peak.png', peak_bar, width = 7, height = 7)

