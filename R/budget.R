# Downlink received power from a link() result. link_budget() has no default
# values for EIRP, antenna gain or losses: the caller supplies every one.
# xu2024_link_budget holds one published set, cited below.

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
#' @seealso [xu2024_link_budget] for a published set of values.
#' @examples
#' # Table I of Xu et al. (2024): one satellite at 600 km, 3.5 GHz.
#' p <- xu2024_link_budget
#' link_budget(link(90, h = 600, f = 3500), eirp_dBW = p$eirp_dBW,
#'             rx_gain_dBi = p$rx_gain_dBi, atm_loss_dB = p$atm_loss_dB,
#'             other_loss_dB = p$other_loss_dB)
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

#' Link budget values from Xu et al. (2024), Table I
#'
#' The single-satellite downlink budget in Table I of Xu, Chen, Fernandez,
#' Gao and Tafazolli, "Enhancement of Direct LEO Satellite-to-Smartphone
#' Communications by Distributed Beamforming", *IEEE Transactions on
#' Vehicular Technology*, 73(8), 11543-11555, August 2024,
#' \doi{10.1109/TVT.2024.3379017}. The values are copied as published.
#'
#' The paper gives a distance, not an altitude or elevation. LeoScope
#' reproduces that distance with a satellite overhead (90 degrees) at 600 km.
#' The transmit antenna gain is already inside the published EIRP, so it is
#' listed for reference only and is not added again. Losses from the
#' transmitter and from the receiver (2 dB each) are summed into
#' `other_loss_dB`.
#'
#' @format A named list:
#' \describe{
#'   \item{distance_km}{Distance, 600 km.}
#'   \item{frequency_MHz}{Operating frequency, 3.5 GHz.}
#'   \item{fspl_dB}{Free-space path loss, 158.9 dB.}
#'   \item{eirp_dBW}{EIRP, 36.7 dBW.}
#'   \item{tx_gain_dBi}{Transmit antenna gain, 37.1 dBi (inside the EIRP).}
#'   \item{rx_gain_dBi}{Receive antenna gain, 0 dBi.}
#'   \item{atm_loss_dB}{Atmospheric losses and rain attenuation, 5 dB.}
#'   \item{tx_loss_dB}{Losses from transmitter, 2 dB.}
#'   \item{rx_loss_dB}{Losses from receiver, 2 dB.}
#'   \item{other_loss_dB}{`tx_loss_dB + rx_loss_dB`, 4 dB.}
#'   \item{rx_power_dBm}{Received power calculated in the paper, -101.2 dBm.}
#' }
#' @examples
#' p <- xu2024_link_budget
#' g <- link(90, h = p$distance_km, f = p$frequency_MHz)
#' link_budget(g, p$eirp_dBW, p$rx_gain_dBi, p$atm_loss_dB, p$other_loss_dB)$rx_power_dBm
#' @export
xu2024_link_budget <- list(
  distance_km = 600,
  frequency_MHz = 3500,
  fspl_dB = 158.9,
  eirp_dBW = 36.7,
  tx_gain_dBi = 37.1,
  rx_gain_dBi = 0,
  atm_loss_dB = 5,
  tx_loss_dB = 2,
  rx_loss_dB = 2,
  other_loss_dB = 2 + 2,
  rx_power_dBm = -101.2
)
