\name{amat_bass_ramp}
\alias{amat_bass_ramp}
\title{Compute Bass Diffusion Demand Ramp Profile}
\usage{
amat_bass_ramp(appraisal_period = 40, p = 0.14, q = 0.85)
}
\arguments{
\item{appraisal_period}{Appraisal period in years (positive integer; default 40).}
\item{p}{Bass innovation coefficient (positive finite number; default 0.14).}
\item{q}{Bass imitation coefficient (non-negative finite number; default 0.85).}
}
\value{
A numeric vector of length \code{appraisal_period} containing Bass adoption
multipliers in \code{(0, 1]} for appraisal years \code{1..appraisal_period}.
}
\description{
Computes annual Bass diffusion adoption multipliers
\eqn{(1 - \exp(-(p + q) t)) / (1 + (q / p) \exp(-(p + q) t))}
for \eqn{t = 1, \dots, \text{appraisal\_period}}.
}
\examples{
ramp <- amat_bass_ramp(20)
res_bass <- amat_run(ramp_profile = ramp)
res_bass$summary
}
