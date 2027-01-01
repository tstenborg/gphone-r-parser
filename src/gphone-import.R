# SPDX-License-Identifier: BSD-3-Clause
# Copyright (c) 2022-2026 Travis Stenborg

# Prepare time series data for import into a dataframe.
# It's assumed the data will be in ".tsf" format.

library(dplyr)   # For manipulating tibbles.
library(readr)   # For reading files and manipulating encodings.

# Function definitions.

import_gphone_data <- function() {

  # This function manages importing gPhone (TSF) data.
  #
  # Input:       None.
  #
  # Output:      A dataframe holding imported gPhone (TSF) data.
  #                Type: data.frame.
  #                N.B. NULL will be returned if the user cancels data import.

  # Initialisations.
  file_handle <- NULL
  file_path_new <- NULL

  # Main function workflow.
  tryCatch(
    {
      # Prompt the user to select a file to import.
      file_path <- rstudioapi::selectFile(caption = "Select gPhone (TSF) File",
                                          filter = "TSF Files (*.tsf)",
                                          existing = TRUE)

      # Exit if the user cancelled file selection.
      if (is.null(file_path) ||
            length(file_path) == 0L ||
            is.na(file_path) ||
            !nzchar(file_path)) {
        message("File selection cancelled.")
        return(invisible(NULL))
      }

      # Estimate the most likely file encoding.
      str_encoding <- arrange(
        guess_encoding(file_path, n_max = -1L, threshold = 0.2),
        desc(confidence)
      )$encoding[1]

      # Ensure a file encoding was detected.
      if (length(str_encoding) == 0L || is.na(str_encoding)) {
        stop("Unable to determine the file's encoding.")
      }

      # Convert ISO-8859-1 encoded files to UTF-8.
      # (A single-byte encoding to variable-width encoding conversion.)
      # UTF-8 has been the default encoding since R 4.2 on Linux, macOS, Windows.
      if (str_encoding == "ISO-8859-1") {
        # Create a unique temporary file name for a UTF-8 version of the data.
        file_path_new <- tempfile(pattern = "gPhone_UTF-8_", fileext = ".tsf")

        file_handle <- file(file_path_new, encoding = "UTF-8")
        writeLines(
          iconv(readLines(file_path), from = str_encoding, to = "UTF-8"),
          file_handle
        )
        close(file_handle)
        file_handle <- NULL
        file_path <- file_path_new   # Redirect file input to the new file.
      }

      ##########################################################################

      # Import time series data into a dataframe.

      # TSF-related initialisations.
      vec_channels <- c("Year", "Month", "Day", "Hour", "Minute", "Second")
      vec_required_tags <- c(
        "TIMEFORMAT", "INCREMENT", "CHANNELS", "UNITS", "UNDETVAL", "DATA"
      )
      # Initialise a named vector for how often each TSF tag occurs.
      vec_tag_counts <- setNames(
        integer(length(vec_required_tags)), vec_required_tags
      )
      # Miscellaneous initialisations.
      vec_n_max <- c(0L)
      vec_skip <- c(0L)
      str_current_section <- NA_character_
      str_previous_section <- NA_character_
      index_skip <- 1L
      num_data_sections <- 0L
      num_lines_total <- 0L
      num_undetermined_value <- NA_real_  # In case "[UNDETVAL]" is missing.
      unit_counter <- 0L
      bool_is_tag_line <- FALSE

      # Initial pass through data.
      file_handle <- file(file_path, "r")  # Open file for reading.
      while (TRUE) {

        line <- readLines(file_handle, n = 1L)

        # Exit if end of file reached.
        if (length(line) == 0L) {
          break
        }

        num_lines_total <- num_lines_total + 1L

        # Count mandatory TSF section declarations in the current line.
        # N.B. grepl() searches a character vector for a pattern.
        # N.B. Here Perl-compatible regex are used, not default R regex.
        #      The regex matches lines like "[UNDETVAL]" or "[UNDETVAL] -9999",
        #      but not "Lorem ipsum dolar [UNDETVAL]" or "[UNDETVAL_XX] -9999".
        if (startsWith(line, "[")) {
          # Capture the current TSF tag.
          # Here, regexec extracts instances of text in square brackets.
          # A successful match produces two elements:
          # a) the tag enclosed in square brackets, and
          # b) the tag stripped of square brackets.
          tag_match <- regexec("\\[([^][:space:]]+)\\]", line)
          tag_parts <- regmatches(line, tag_match)[[1]]
          if (length(tag_parts) < 2L) {
            stop("Malformed TSF section declaration.")
          }

          # Get the tag, stripped of enclosing square brackets.
          str_previous_section <- str_current_section
          str_current_section <- tag_parts[2L]
          bool_is_tag_line <- TRUE

          if ((!is.na(str_previous_section)) && (str_previous_section == "DATA")) {
            vec_skip <- c(vec_skip, 0L)
            vec_n_max <- c(vec_n_max, 0L)
            index_skip <- index_skip + 1L
          }

          # Increment the count of any required TSF tags.
          i <- match(str_current_section, vec_required_tags)
          if (!is.na(i)) {
            vec_tag_counts[vec_required_tags[i]] <-
              vec_tag_counts[vec_required_tags[i]] + 1L
          }
        }

        # Process current TSF section.
        if (bool_is_tag_line) {
          # Begin tag line processing. #########################################
          if (str_current_section == "DATA") {
            num_data_sections <- num_data_sections + 1L

          } else if (str_current_section == "UNDETVAL") {
            # "[UNDETVAL]" specifies a placeholder value for missing, null or
            # undetermined data. Get the UNDETVAL placeholder value.
            # N.B. "trimws" trims leading and trailing whitespace.
            num_undetermined_value <- as.numeric(trimws(substring(line, 11L)))

          } else if (str_current_section == "UNITS") {
            # If relevant, initialise a UNITS vector.
            vec_units <- rep(NA, length(vec_channels) - 6L)
          }

          bool_is_tag_line <- FALSE
          # End tag line processing. ###########################################

        } else if (str_current_section == "DATA") {
          vec_n_max[index_skip] <- vec_n_max[index_skip] + 1L
          next

        } else if (str_current_section == "CHANNELS") {
          # Build the list of channel (variable) names.
          vec_channels <- append(
            vec_channels,
            tail(strsplit(line, ":", fixed = TRUE)[[1]], n = 1L)
          )

        } else if (str_current_section == "UNITS") {
          # Build the list of units.
          unit_counter <- unit_counter + 1L
          vec_units[unit_counter] <- trimws(line)
        }

        # Assume the line won't be imported if it doesn't hold data.
        vec_skip[index_skip] <- vec_skip[index_skip] + 1L
      }

      # Close file.
      close(file_handle)
      file_handle <- NULL

      # Ensure all mandatory TSF sections are present.
      if (any(vec_tag_counts == 0L)) {
        stop(
          "Missing mandatory TSF section(s): ",
          paste(names(vec_tag_counts)[vec_tag_counts == 0L], collapse = ", ")
        )
      }

      # Ensure non-repeatable TSF sections occur exactly once.
      vec_single_tags <- setdiff(vec_required_tags, "DATA")
      if (any(vec_tag_counts[vec_single_tags] > 1L)) {
        stop(
          "Duplicate TSF section(s): ",
          paste(
            names(vec_tag_counts[vec_single_tags])[
              vec_tag_counts[vec_single_tags] > 1L
            ],
            collapse = ", "
          )
        )
      }

      # Ensure a single, valid [UNDETVAL] placeholder value was present.
      # E.g.,: [UNDETVAL] -9999
      if (length(num_undetermined_value) != 1L ||
          !is.finite(num_undetermined_value)) {
        stop("Missing or invalid [UNDETVAL] declaration.")
      }

      # Ensure that each data measurement channel has exactly one unit.
      num_channels <- length(vec_channels) - 6L
      if (unit_counter != num_channels) {
        stop(
          "TSF channel/unit mismatch: ", num_channels, " channels, ",
          unit_counter, " units."
        )
      }
      # Also ensure that at least one data measurement channel exists.
      if (num_channels < 1L) {
        stop("No measurement channels were declared.")
      }

      # Quantify file lines read.
      cat("\n\nData lines read: ", num_lines_total - sum(vec_skip),
          ".\nTotal lines read: ", num_lines_total, ".\n", sep = "")


      # Second pass through data.
      #
      # Assume the first six columns are date-time data.
      # N.B. This will apply a default UTC time zone, likely inconsistent with
      #      the source data. The source data doesn't supply an alternative.
      #
      # For a continuous DATA section, use default column data type inference.
      #
      # For discontinuous DATA sections, and asymmetric data distributions,
      # automatic column data type inference may yield different results for
      # each section. To ameliorate this, import columns as character data
      # initially, then perform column data type inference after tibble
      # binding.
      #
      list_tibbles <- vector("list", num_data_sections)  # A list of empty elements.
      skip_cumulative <- 0
      for (i in 1:num_data_sections) {
        skip_cumulative <- skip_cumulative + vec_skip[i]
        list_tibbles[[i]] <- mutate(
          .data = read_table(
            file_path,
            col_names = FALSE,
            col_types = if (num_data_sections > 1) cols(.default = "c") else NULL,
            skip = skip_cumulative,
            n_max = vec_n_max[i],
            skip_empty_rows = FALSE
          ),
          "Date-Time" = lubridate::ymd_hms(
            paste0(X1, "-", X2, "-", X3, " ", X4, ":", X5, ":", X6)
          ),
          .keep = "unused",
          .before = "X7"
        )
        skip_cumulative <- skip_cumulative + vec_n_max[i]
      }
      if (num_data_sections > 1) {
        gphone_data <- bind_rows(list_tibbles) |> type_convert()
      } else {
        gphone_data <- bind_rows(list_tibbles)
      }

      # Process [UNDETVAL] (undetermined value) data.
      # Replace [UNDETVAL] placeholder values with NA_real_, R's built-in
      # constant for missing double precision floating point values.
      # N.B. Assume the leading date-time column values don't need adjustment.
      # N.B. Performing a numeric equivalence test here is more robust at
      #      finding placeholder values than a string-based search via the "na"
      #      parameter of the read_table() function.
      for (i in 2L:ncol(gphone_data)) {
        if (is.numeric(gphone_data[[i]])) {
          idx <- which(gphone_data[[i]] == num_undetermined_value)
          gphone_data[[i]][idx] <- NA_real_
        }
      }

      # Give meaningful names to the columns from seven onwards.
      colnames(gphone_data)[2L:(length(vec_channels) - 5L)] <- paste(
        vec_channels[7L:length(vec_channels)], paste0("(", vec_units, ")")
      )

      return(gphone_data)
    },
    finally = {
      # Retry closing any file connection left open after errors.
      if (!is.null(file_handle)) {
        try(close(file_handle), silent = TRUE)
        file_handle <- NULL
      }

      # Delete any temporary file copies made for encoding conversion purposes.
      if (!is.null(file_path_new)) {
        unlink(file_path_new)
      }
    }
  )
}

# Import gPhone data.
# N.B. If a user cancels data importing, previously imported data are retained.
new_gphone_data <- import_gphone_data()
if (!is.null(new_gphone_data)) {
  gphone_data <- new_gphone_data
  View(gphone_data)
  cat("\nImport complete.\n", sep = "")
}
rm(new_gphone_data)
invisible(gc())  # Run garbage collection without reporting details.
