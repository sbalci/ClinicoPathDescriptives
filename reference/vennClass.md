# Venn Diagram

Generates a Venn Diagram and an Upset diagram from selected categorical
variables. This function converts specified variables to logical values
based on a chosen "true" level. Two visual outputs are produced: a Venn
diagram (via ggvenn) and an Upset plot (via UpSetR or ComplexUpset).
Additionally, a summary table of "true" counts for each variable is
provided.

ComplexUpset features include advanced styling, statistical annotations,
custom sorting, and enhanced theming options for publication-ready
figures.

## Value

The function produces a Venn diagram and an Upset diagram.

## Super classes

[`jmvcore::Analysis`](https://rdrr.io/pkg/jmvcore/man/Analysis.html) -\>
`vennBase` -\> `vennClass`

## Methods

### Public methods

- [`vennClass$asSource()`](#method-vennClass-asSource)

- [`vennClass$clone()`](#method-vennClass-clone)

Inherited methods

- [`jmvcore::Analysis$.createImage()`](https://rdrr.io/pkg/jmvcore/man/Analysis.html#method-.createImage)
- [`jmvcore::Analysis$.createImages()`](https://rdrr.io/pkg/jmvcore/man/Analysis.html#method-.createImages)
- [`jmvcore::Analysis$.createPlotObject()`](https://rdrr.io/pkg/jmvcore/man/Analysis.html#method-.createPlotObject)
- [`jmvcore::Analysis$.getSessionTemp()`](https://rdrr.io/pkg/jmvcore/man/Analysis.html#method-.getSessionTemp)
- [`jmvcore::Analysis$.load()`](https://rdrr.io/pkg/jmvcore/man/Analysis.html#method-.load)
- [`jmvcore::Analysis$.render()`](https://rdrr.io/pkg/jmvcore/man/Analysis.html#method-.render)
- [`jmvcore::Analysis$.save()`](https://rdrr.io/pkg/jmvcore/man/Analysis.html#method-.save)
- [`jmvcore::Analysis$.savePart()`](https://rdrr.io/pkg/jmvcore/man/Analysis.html#method-.savePart)
- [`jmvcore::Analysis$.setCheckpoint()`](https://rdrr.io/pkg/jmvcore/man/Analysis.html#method-.setCheckpoint)
- [`jmvcore::Analysis$.setParent()`](https://rdrr.io/pkg/jmvcore/man/Analysis.html#method-.setParent)
- [`jmvcore::Analysis$.setReadDatasetHeaderSource()`](https://rdrr.io/pkg/jmvcore/man/Analysis.html#method-.setReadDatasetHeaderSource)
- [`jmvcore::Analysis$.setReadDatasetSource()`](https://rdrr.io/pkg/jmvcore/man/Analysis.html#method-.setReadDatasetSource)
- [`jmvcore::Analysis$.setResourcesPathSource()`](https://rdrr.io/pkg/jmvcore/man/Analysis.html#method-.setResourcesPathSource)
- [`jmvcore::Analysis$.setStatePathSource()`](https://rdrr.io/pkg/jmvcore/man/Analysis.html#method-.setStatePathSource)
- [`jmvcore::Analysis$addAddon()`](https://rdrr.io/pkg/jmvcore/man/Analysis.html#method-addAddon)
- [`jmvcore::Analysis$asProtoBuf()`](https://rdrr.io/pkg/jmvcore/man/Analysis.html#method-asProtoBuf)
- [`jmvcore::Analysis$check()`](https://rdrr.io/pkg/jmvcore/man/Analysis.html#method-check)
- [`jmvcore::Analysis$init()`](https://rdrr.io/pkg/jmvcore/man/Analysis.html#method-init)
- [`jmvcore::Analysis$optionsChangedHandler()`](https://rdrr.io/pkg/jmvcore/man/Analysis.html#method-optionsChangedHandler)
- [`jmvcore::Analysis$postInit()`](https://rdrr.io/pkg/jmvcore/man/Analysis.html#method-postInit)
- [`jmvcore::Analysis$print()`](https://rdrr.io/pkg/jmvcore/man/Analysis.html#method-print)
- [`jmvcore::Analysis$readDataset()`](https://rdrr.io/pkg/jmvcore/man/Analysis.html#method-readDataset)
- [`jmvcore::Analysis$run()`](https://rdrr.io/pkg/jmvcore/man/Analysis.html#method-run)
- [`jmvcore::Analysis$serialize()`](https://rdrr.io/pkg/jmvcore/man/Analysis.html#method-serialize)
- [`jmvcore::Analysis$setError()`](https://rdrr.io/pkg/jmvcore/man/Analysis.html#method-setError)
- [`jmvcore::Analysis$setStatus()`](https://rdrr.io/pkg/jmvcore/man/Analysis.html#method-setStatus)
- [`jmvcore::Analysis$translate()`](https://rdrr.io/pkg/jmvcore/man/Analysis.html#method-translate)
- `vennBase$initialize()`

------------------------------------------------------------------------

### `vennClass$asSource()`

Generate R source code for venn diagram analysis

#### Usage

    vennClass$asSource()

#### Returns

Character string with R syntax for reproducible analysis

------------------------------------------------------------------------

### `vennClass$clone()`

The objects of this class are cloneable with this method.

#### Usage

    vennClass$clone(deep = FALSE)

#### Arguments

- `deep`:

  Whether to make a deep clone.

## Examples

``` r
if (FALSE) { # \dontrun{
# The bundled `histopathology` dataset ships with this package.
data(histopathology)

# NOTE on var1true..var7true: these are jamovi `Level` options. The compiler
# forbids a `default:` on a Level, so the generated wrapper declares every
# one of them WITHOUT a default and they are all required arguments. Pass
# NULL for the levels whose variable is not in play.

# Example 1: two markers, classic ggvenn diagram
venn(data = histopathology,
     var1 = "LVI", var1true = "Present",
     var2 = "PNI", var2true = "Present",
     var3 = NULL, var3true = NULL, var4 = NULL, var4true = NULL,
     var5 = NULL, var5true = NULL, var6 = NULL, var6true = NULL,
     var7 = NULL, var7true = NULL)

# Example 2: three markers with the advanced ggVennDiagram engine
venn(data = histopathology,
     var1 = "LVI", var1true = "Present",
     var2 = "PNI", var2true = "Present",
     var3 = "LymphNodeMetastasis", var3true = "Present",
     var4 = NULL, var4true = NULL, var5 = NULL, var5true = NULL,
     var6 = NULL, var6true = NULL, var7 = NULL, var7true = NULL,
     show_ggVennDiagram = TRUE,
     regionLabels = "both",
     clinicalSummary = TRUE)

# Example 3: UpSet-style intersection plot with percentage labels
venn(data = histopathology,
     var1 = "LVI", var1true = "Present",
     var2 = "PNI", var2true = "Present",
     var3 = "PreinvasiveComponent", var3true = "Present",
     var4 = NULL, var4true = NULL, var5 = NULL, var5true = NULL,
     var6 = NULL, var6true = NULL, var7 = NULL, var7true = NULL,
     show_complexUpset = TRUE,
     sortBy = "freq",
     minSize = 5,
     showAnnotations = TRUE)

# Example 4: five sets - ggVennDiagram handles 5+ sets, ggvenn does not
venn(data = histopathology,
     var1 = "LVI", var1true = "Present",
     var2 = "PNI", var2true = "Present",
     var3 = "PreinvasiveComponent", var3true = "Present",
     var4 = "LymphNodeMetastasis", var4true = "Present",
     var5 = "Mortality5yr", var5true = "Dead",
     var6 = NULL, var6true = NULL, var7 = NULL, var7true = NULL,
     show_ggvenn = FALSE,
     show_ggVennDiagram = TRUE,
     regionLabels = "percent",
     colorPalette = "viridis")
} # }
```
