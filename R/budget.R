# Downlink received power from a link() result. LeoScope ships no default
# values for EIRP, antenna gain or losses: the caller supplies every one.

budget_inputs <- c("eirp_dBW", "rx_gain_dBi", "atm_loss_dB", "other_loss_dB")

#' Add a simple downlink power budget to a link geometry
#'
#' Received power is
#' `EIRP + receive antenna gain - free-space loss - atmospheric loss - other losses`.
#' There are no default values: supply every term, one value shared by all
#' rows or one value per row of `x`.
#'
#' @param x A data frame returned by [link()].
#' @param eirp_dBW Satellite EIRP towards the observer, in dBW.
#' @param rx_gain_dBi Receive antenna gain at the observer, in dBi.
#' @param atm_loss_dB Atmospheric loss on the path, in dB (0 or more).
#' @param other_loss_dB Any further losses, such as polarisation mismatch or
#'   pointing, in dB (0 or more).
#' @return `x` with the four inputs added as columns, plus `rx_power_dBW` and
#'   `rx_power_dBm`.
#' @examples
#' \dontrun{
#' # Replace each my_* value with your own reference value.
#' link_budget(link(c(45, 52)), eirp_dBW = my_eirp_dBW, rx_gain_dBi = my_gain_dBi,
#'             atm_loss_dB = my_atm_loss_dB, other_loss_dB = my_other_loss_dB)
#' }
#' @export
link_budget <- function(x, eirp_dBW, rx_gain_dBi, atm_loss_dB, other_loss_dB) {
  if (!is.data.frame(x) || !"fspl_dB" %in% names(x)) {
    stop("`x` must be a data frame returned by link().", call. = FALSE)
  }
  args <- list(eirp_dBW = if (!missing(eirp_dBW)) eirp_dBW,
               rx_gain_dBi = if (!missing(rx_gain_dBi)) rx_gain_dBi,
               atm_loss_dB = if (!missing(atm_loss_dB)) atm_loss_dB,
               other_loss_dB = if (!missing(other_loss_dB)) other_loss_dB)
  absent <- names(args)[vapply(args, is.null, logical(1))]
  if (length(absent) > 0) {
    stop(sprintf("Supply %s. LeoScope has no default link budget values.",
                 paste0("`", absent, "`", collapse = ", ")), call. = FALSE)
  }
  check_range(eirp_dBW, "eirp_dBW", -Inf, Inf)
  check_range(rx_gain_dBi, "rx_gain_dBi", -Inf, Inf)
  check_range(atm_loss_dB, "atm_loss_dB", 0, Inf)
  check_range(other_loss_dB, "other_loss_dB", 0, Inf)
  for (nm in names(args)) check_length(args[[nm]], nrow(x), nm)

  n <- nrow(x)
  x$eirp_dBW <- rep_len(eirp_dBW, n)
  x$rx_gain_dBi <- rep_len(rx_gain_dBi, n)
  x$atm_loss_dB <- rep_len(atm_loss_dB, n)
  x$other_loss_dB <- rep_len(other_loss_dB, n)
  x$rx_power_dBW <- x$eirp_dBW + x$rx_gain_dBi - x$fspl_dB - x$atm_loss_dB - x$other_loss_dB
  x$rx_power_dBm <- x$rx_power_dBW + 30
  x
}
