# 1. Install Rd2md if you don't have it
#install.packages("Rd2md")
library(Rd2md)

#Create pdf file
#set "PATH=C:\Users\Remi\AppData\Local\Programs\MiKTeX\miktex\bin\x64;%PATH%"
#"C:\Program Files\R\R-4.6.2\bin\x64\R.exe" CMD Rd2pdf -o /BioSIM.API.pdf .


GetFilePath = function(name)
{
	GetFilePath <- paste("E:/BioSIM_API/", name, sep='')
}

setwd("E:/BioSIM_API/")




# 1. Read package metadata from DESCRIPTION
desc <- as.list(read.dcf("DESCRIPTION")[1, ])
pkg_name    <- desc$Package
pkg_title   <- gsub("\\s+", " ", desc$Title)
pkg_version <- desc$Version
pkg_desc    <- gsub("\\s+", " ", desc$Description)

# 2. Ensure output folder exists
out_dir <- "BioSIM.API.wiki"
dir.create(out_dir, showWarnings = FALSE)

# 3. Parse all .Rd files in man/ using R's native parser
rd_files <- sort(list.files("man", pattern = "\\.Rd$", full.names = TRUE))

extract_rd_title <- function(rd_path) 
{
  rd <- tools::parse_Rd(rd_path)
  tags <- sapply(rd, attr, "Rd_tag")
  title_idx <- which(tags == "\\title")
  if (length(title_idx) == 0) return("")
  # Flatten nested Rd text elements cleanly
  title_txt <- paste(unlist(rd[[title_idx]]), collapse = "")
  trimws(gsub("\\s+", " ", title_txt))
}

# 4. Build the Home.md header and Markdown table
home_lines <- c(
  sprintf("# %s (v%s)", pkg_name, pkg_version),
  "",
  sprintf("**%s**", pkg_title),
  "",
  pkg_desc,
  "",
  "The BioSIM.API package is meant to provide a interface to the BioSIM Web API that implements the [BioSIM application](https://cfs.nrcan.gc.ca/projects/133) developed by the Canadian Forest Service.",
  "---",
  "",
  "## Function Reference",
  "",
  "| Function | Description |",
  "| :--- | :--- |"
)

sidebar_lines <- c(
  sprintf("### %s", pkg_name),
  "- [[Home]]",
  ""
)

for (f in rd_files) 
{
	print(basename(f));
	# Lire le fichier .Rd et le convertir en texte Markdown
	out_file <- file.path("BioSIM.API.wiki", sub("\\.Rd$", ".md", basename(f)));

	# Lire le fichier .Rd et le convertir en texte Markdown
	rd_text <- read_rdfile(f);
	md_text <- as_markdown(rd_text);

	# Enregistrer le résultat dans votre fichier de sortie
	writeLines(md_text, out_file);

	page_name <- sub("\\.Rd$", "", basename(f));
	# Skip package-level overview page if named BioSIM.API-package
	if (grepl("-package$", page_name)) next;

	fn_title <- extract_rd_title(f);
	# Escape any pipe characters so the Markdown table doesn't break
	fn_title <- gsub("\\|", "\\\\|", fn_title);

	home_lines <- c(home_lines, sprintf("| [[%s]] | %s |", page_name, fn_title));
	sidebar_lines <- c(sidebar_lines, sprintf("- [[%s]]", page_name));
}

#add additional_wiki

home_lines <- c(home_lines, readLines( "BioSIM.API.wiki/additional_wiki.md" ));


# 5. Write Home.md and _Sidebar.md
writeLines(home_lines, file.path(out_dir, "Home.md"));
writeLines(sidebar_lines, file.path(out_dir, "_Sidebar.md"));
