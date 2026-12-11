# -- Libraries -- 
library(tidyverse)
library(readxl)


# -- Datasets --
# folders
finput  <- "data/raw/"
foutput <- "data/"

# load datasets
IEA_WEB   <- read_xlsx(here::here(paste0(finput, "IEA_WEB.xlsx")), 
                       sheet = "TimeSeries_1971-2024", skip = 1)

OWB_WDI   <- read_csv(here::here(paste0(finput, "OWB_WDI.csv")))
OECD_STAN <- read_csv(here::here(paste0(finput, "OECD_STAN.csv")))

# load data from figures
STANFORD_4_2_1  <- read_csv(here::here(paste0(finput, "fig_4.2.1.csv")))
STANFORD_4_2_4  <- read_csv(here::here(paste0(finput, "fig_4.2.4.csv")))
STANFORD_4_2_11 <- read_csv(here::here(paste0(finput, "fig_4.2.11.csv")))
STANFORD_4_2_12 <- read_csv(here::here(paste0(finput, "fig_4.2.12.csv")))
STANFORD_4_3_12 <- read_csv(here::here(paste0(finput, "fig_4.3.12.csv")))


# -- Datasets Manipulation --
COUNTRIES <- c("United States", "France", "Germany", "Poland")


# [IEA]
# select and update columns
IEA_WEB <- IEA_WEB %>%
  select(-c(`NoCountry`, `NoProduct`, `NoFlow`, `2024 Provisional`), -c(`1971`:`2000`)) %>%
  rename(
    country = Country,
    product = Product,
    flow = Flow
  ) %>%
  filter(country %in% COUNTRIES)

# select, update, and pivot columns
IEA_WEB <- IEA_WEB %>%
  mutate(across(`2001`:`2023`, 
                ~ coalesce(suppressWarnings(as.numeric(.x)), 0))) %>%
  pivot_longer(
    cols = `2001`:`2023`,
    names_to = "year",
    values_to = "flow_value"
  )
  

# [Our World Bank]
# select and rename columns
OWB_WDI <- OWB_WDI %>%
  select(-`Series Code`) %>%
  rename(
    country = `Country Name`,
    code    = `Country Code`,
    series  = `Series Name`,
  ) %>%
  rename_with(
    .fn   = ~ as.character(2001:2025),
    .cols = `2001 [YR2001]`:`2025 [YR2025]`
  )

# select, update, and pivot columns
OWB_WDI <- OWB_WDI %>%
  mutate(across(`2001`:`2025`,
                  ~ coalesce(suppressWarnings(as.numeric(.x)), 0))) %>%
  pivot_longer(
    cols = `2001`:`2025`,
    names_to = "year",
    values_to = "series_value"
  )


# [OECD]
# select columns
OECD_STAN <- OECD_STAN %>%
  select(`Frequency of observation`, `Reference area`, `Economic activity`, 
         `Measure`, `Price base`, `Unit of measure`, `TIME_PERIOD`, 
         `OBS_VALUE`, `UNIT_MULT`, `Unit multiplier`)

# update and rename columns
OECD_STAN <- OECD_STAN %>%
  mutate(
    unit_mult = case_when(
      `Unit multiplier` == "Millions" ~ `UNIT_MULT` * 1000000,
      `Unit multiplier` == "Thousands" ~ `UNIT_MULT` * 1000,
      TRUE ~ 0
    )
  ) %>%
  select(-c(`UNIT_MULT`, `Unit multiplier`)) %>%
  rename(
    freq = `Frequency of observation`,
    country = `Reference area`,
    activity = `Economic activity`,
    measure = `Measure`,
    price_base = `Price base`,
    unit_of_measure = `Unit of measure`,
    year = `TIME_PERIOD`,
    obs  = `OBS_VALUE`
  )


# [Stanford AI Index]
# combine figure data
STANFORD_INVEST <- STANFORD_4_2_1 %>%
  left_join(STANFORD_4_2_4,  by = "Year") %>%
  left_join(STANFORD_4_2_11, by = "Year")

# rename columns
STANFORD_INVEST <- STANFORD_INVEST %>%
  rename(
    year = `Year`,                                           
    event = `Event Type`,
    usd_funding_billions = `Funding in USD (billions)`,
    n_companies = `Number of companies`,
    total_funding_billions = `Total investment (in billions of US dollars)`,
    region = `Label`,
  )

# combine figure data
STANFORD_DIFFUSION <- STANFORD_4_2_12 %>%
  left_join(STANFORD_4_3_12, by = join_by(Country == Economy)) %>%
  mutate(Label = case_when(
    Country == "United States" ~ "United States",
    Country == "China" ~ "China",
    TRUE ~ "Europe"
  ))

# update and rename columns
STANFORD_DIFFUSION <- STANFORD_DIFFUSION %>%
  mutate(across(`H1 2025 AI Diffusion`:`H2 2025 AI Diffusion`,
                ~ coalesce(suppressWarnings(as.numeric(.x)), 0))) %>%
  rename(
    total_funding_billions = `Total Investment (in Billions of U.S. Dollars)`,
    country = `Country`,
    h1_2025_diffusion = `H1 2025 AI Diffusion`,
    h2_2025_diffusion = `H2 2025 AI Diffusion`,
    region = `Label`,
  )

# combine figure data
STANFORD <- STANFORD_INVEST %>% 
  left_join(STANFORD_DIFFUSION, by = "region")


# -- Save Data --
write_csv(IEA_WEB, here::here(paste0(foutput, "cleaned-IEA_WEB.csv")))
write_csv(OWB_WDI, here::here(paste0(foutput, "cleaned-OWB_WDI.csv")))
write_csv(OECD_STAN, here::here(paste0(foutput, "cleaned-OECD_STAN.csv")))
write_csv(STANFORD_INVEST, here::here(paste0(foutput, "cleaned-STANFORD_INVEST.csv")))
write_csv(STANFORD_DIFFUSION, here::here(paste0(foutput, "cleaned-STANFORD_DIFFUSION.csv")))
write_csv(STANFORD, here::here(paste0(foutput, "cleaned-STANFORD.csv")))