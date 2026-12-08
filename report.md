# Does adding pitch-class information change music clusters?

## What data I collected?

I used Fang Zhou’s *Geographical Origin of Music* dataset from UCI. Each of its 1,059 rows represents one recording from a personal collection spanning 33 countries or areas and focused on traditional, ethnic, and world music. The paired tables contain 68 timbre features and 116 expanded audio features. The audit recovered all 68 shared columns exactly in the original recording order. The 48 remaining expanded features are described by UCI as chromatic. I excluded the two geographic columns from both fits. [Dataset DOI](https://doi.org/10.24432/C5VK5D) · [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/)

## Why is this topic interesting or important to me?

I’ve been a musician my whole life, and most of that time has been spent playing guitar or singing in choirs. One thing I listen for in choir is the way a well-tuned chord rings. Each voice already contains overtones, and when the singers tune a chord closely, some of those overtones line up and become easier to hear. On electric guitar, I can change the tone color of a single note by adding distortion, which brings out upper harmonics, or by changing how I pick the string, which changes its attack. Those experiences made me curious about what makes two recordings sound similar. If I group recordings by timbre first, how much do those groups change when I also account for which pitch classes are prominent?

## How did I analyze the data?

For each representation I fit k-means for k = 2–8 on the full collection. The objective is to minimize $\sum_i \lVert x_i - \mu_{c_i} \rVert^2$, where $x_i$ is a recording’s audio vector, $c_i$ its assigned cluster, and $\mu_{c_i}$ that cluster’s mean vector. In the basic iteration, each recording goes to its nearest centroid, then the centroid is updated to the mean of its assigned recordings. I used R’s Hartigan–Wong implementation with 25 starts and a 100-iteration limit. Seed 42 produced the primary fits, and seeds 17 and 73 tested sensitivity to initialization.

The supplied features have near-unit standard deviations and were used without further scaling. Adding 48 audio coordinates adds 48 squared differences to each pair’s timbre distance squared, so two recordings that are close in timbre can be farther apart in the expanded space. I compared paired assignments with adjusted Rand index (ARI), which measures agreement adjusted for chance and ignores label names. Mean silhouette measures separation within each fit’s own audio space.

## What did I find?

Adding pitch-class information changed which recordings the algorithm grouped together. As a guitarist, I think of playing a riff and then moving it up a whole step while keeping the same amp settings and picking style. I’d still recognize the tone of my guitar, but different notes would stand out. That led me to ask whether recordings with similar tone colors would still group together once the algorithm also considered which pitch classes were prominent.

With four groups (*k* = 4), the answer depended on the group. Of the 401 recordings in timbre group T2, 329 (82.0%) stayed together in expanded group E2. Timbre group T1 split across all four expanded groups. Its largest share was just 77 of 226 recordings (34.1%). Adding pitch-class features preserved much of T2 while dividing T1 more evenly.

**Table 1. Membership counts at *k* = 4.** Read across each row to see where recordings from a timbre-only group (T) landed after pitch-class features were added (E).

| Timbre group | E1 | E2 | E3 | E4 | Total |
|:-------------|---:|---:|---:|---:|------:|
| T1 | 77 | 68 | 19 | 62 | 226 |
| T2 | 0 | 329 | 8 | 64 | 401 |
| T3 | 59 | 159 | 6 | 64 | 288 |
| T4 | 116 | 0 | 10 | 18 | 144 |
| **Total** | **252** | **556** | **43** | **208** | **1,059** |

Across all 1,059 recordings, the two four-group solutions had an adjusted Rand index (ARI) of **0.225**, indicating limited agreement about which recordings belonged together. Within each feature set, all three tested seeds produced the same four groups. The expanded grouping was more sensitive to initialization at *k* = 8, where the lowest ARI between two seeds was **0.603**.

I’d be most interested in listening to recordings from T1. Could I hear a shared tone color across that group? Would I hear a similarity in pitch content among the 77 recordings that landed in E1 that distinguished them from the 68 in E2? The silhouette scores describe how well the groups separate in the measured features. The individual chromatic columns have no verified musical labels, so listening to those recordings would help test whether the distinctions the algorithm found are audible.