library(piggyback)



setwd("E:/BioSIM_API/")


# Create Rd documentation into man sub directory
devtools::document();
# Build pdf from man sub directory and output it into docs
devtools::build_manual(path = "docs");

#create gihub wiki
source("CreateWiki.R");



# check that the package is valid
devtools::check();



# Output a binary package (.zip on Windows / .tgz on macOS) to a custom folder
# devtools::build(path = "builds/", binary = TRUE);


# 1. Build the package locally (returns the path to the .tar.gz file)
# Output a source package (.tar.gz) to a custom folder
pkg_path <- devtools::build(path = "builds/");
sha <- digest::digest(pkg_path, algo = "sha256", file = TRUE);


# Example: pkg_path <- "builds/mypackage_1.2.3.tar.gz"
pkg_version <- paste0("v",sub("^.*_(.*)\\.(tar\\.gz|zip|tgz)$", "\\1", basename(pkg_path)))



# 2. Create a new GitHub release (skip if the tag already exists)
suppressWarnings(
  piggyback::pb_new_release(repo = "RNCan/BioSIM.API", tag = pkg_version)
)


# 3. Upload the built artifact to that release
piggyback::pb_upload(file = pkg_path, repo = "RNCan/BioSIM.API", tag = pkg_version, overwrite = TRUE)




# Option B: Direct URL (for public repos, or with auth_token for private repos)
remotes::install_url("https://github.com/RNCan/BioSIM.API/releases/tag/v0.1.2" )
 
 auth_token = remotes:::github_pat()

