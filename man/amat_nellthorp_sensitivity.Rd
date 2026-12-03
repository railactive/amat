\name{amat_nellthorp_sensitivity}
\alias{amat_nellthorp_sensitivity}
\title{Nellthorp et al. (2026) Sensitivity Comparison}
\usage{
amat_nellthorp_sensitivity(res, bass_res = NULL)
}
\arguments{
\item{res}{Output list from \code{\link{amat_run}}.}
\item{bass_res}{Optional output list from \code{\link{amat_run}} evaluated with a \code{ramp_profile}.}
}
\value{
A \code{data.frame} with columns \code{Scenario}, \code{PVB}, \code{PVC},
\code{NPV}, and \code{BCR} comparing \code{Standard_TAG},
\code{Non_Overlapping_HEAT_Decong_Only} (excluding \code{Journey Ambience} and
\code{Economy: Absenteeism}), and when \code{bass_res} is provided,
\code{Bass_Lagged_Standard_TAG} and \code{Combined_Bass_Non_Overlapping}.
}
\description{
Produces a sensitivity table following Nellthorp et al. (2026) comparing
full DfT TAG appraisal totals against non-overlapping HEAT and decongestion
benefits, optionally paired with Bass-ramped demand adoption results.
}
\examples{
res <- amat_run()
res_bass <- amat_run(ramp_profile = amat_bass_ramp(20))
amat_nellthorp_sensitivity(res, res_bass)
}
