# Rain and Rides Review: Sample problem statement

**Classroom example.** Treat this statement as already approved for the exercise. No actual team approval or user interview is implied.

A bike-share operations analyst preparing a monthly staffing review needs to compare recorded NYC rides on eligible wet and dry days. Trip files and station weather are checked separately today in this scenario. A missing trip delivery can be mistaken for a zero-ride day, and a weather correction can change a past result without making the change easy to explain.

A pipeline operator supports that review by checking deliveries, validating corrections and recovering affected dates. The proposed report differs from a simple monthly totals chart: it shows rides per eligible day alongside the number of dates used, exclusions and last successful publication. The analyst can check both bars against the published data and still see the last trusted report if a new input fails validation. This is a descriptive review, not a forecast or a staffing recommendation based on a causal claim.

Scope is one completed NYC archive month, one public weather station and a locally runnable pipeline using public sources. No personal data, individual rider tracking, live network of stations, paid infrastructure or cloud deployment is needed. The plan uses aggregate counts and follows the source terms; it does not redistribute raw trip extracts.
