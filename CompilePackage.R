library(piggyback)



setwd("E:/BioSIM_API/")


# Create Rd documentation into man sub directory
devtools::document();
# Build pdf from man sub directory and output it into docs
system("R CMD Rd2pdf --force --no-preview -o docs/BioSIM_API_Manual.pdf .")



#create gihub wiki
source("CreateWiki.R");

#commit BioSIM.API.wiki




# check that the package is valid
devtools::check();



# Build the package locally (returns the path to the .tar.gz file)
# Output a source package (.tar.gz) to a custom folder
pkg_path <- devtools::build(path = "builds/");
sha <- digest::digest(pkg_path, algo = "sha256", file = TRUE);


# Example: pkg_path <- "builds/mypackage_1.2.3.tar.gz"
pkg_version <- paste0("v",sub("^.*_(.*)\\.(tar\\.gz|zip|tgz)$", "\\1", basename(pkg_path)));


# Create a new GitHub release (skip if the tag already exists)
suppressWarnings(
  piggyback::pb_new_release(repo = "RNCan/BioSIM.API", tag = pkg_version)
);


# Upload the built artifact to that release
piggyback::pb_upload(file = pkg_path, repo = "RNCan/BioSIM.API", tag = pkg_version, overwrite = TRUE);



