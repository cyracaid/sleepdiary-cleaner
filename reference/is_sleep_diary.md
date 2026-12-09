# Test whether an object is a sleep_diary

Test whether an object is a sleep_diary

## Usage

``` r
is_sleep_diary(x)
```

## Arguments

- x:

  Any object.

## Value

Logical scalar.

## Examples

``` r
is_sleep_diary(new_sleep_diary(data.frame(pid = 1)))
#> [1] TRUE
is_sleep_diary(data.frame(pid = 1))
#> [1] FALSE
```
