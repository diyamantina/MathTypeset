# Looks the owner has approved by eye

A look listed here was judged on a printed page. It is changed only after the owner has seen the old and the new page side by side and chosen the new one. A yes to a description is not enough: the first entry was changed on such a yes and had to be taken back.

## The limits of a display integral stand above and below the sign (2026-12-16)

- DOCUMENTED (`issues/2026-12-16-the-limits-beside-a-display-integral-look-wrong.md`): six documents were printed with `f0157bc`, where the limits are above and below, and with `1e44d96`, where they are beside the sign. The owner preferred the first on all six.
- MEASURED (`MathIntegralLimitsTests`): the two limits of `\int` and `\oint` are centred on the sign, one above and one below, as for `\sum`. The layout of `1e44d96` fails that test for the two integrals and for no other operator.
- MEASURED (`MathTortureTests`, `Tests/Torture/expected.txt`): the coordinates of the integral in the torture formulas are the ones of before `1e44d96`.
- DOCUMENTED (`plain.tex`): `\int` and `\oint` are declared with `\nolimits`, so TeX sets the limits beside the sign, at its top and its bottom. This package differs on purpose. A comparison with TeX will show the difference, and it is not a fault to mend.
- In a line of text the limits stay beside the sign, for every operator (for the integrals, the same test).

## Why the version beside the sign looked wrong

DERIVED (`layoutScripts` and `superscriptShiftUp`, `subscriptShiftDown` in `MathTypeset.Layout.Metrics`): with a font's MATH table the shifts are constants of the text size, whatever the height of the base. Beside a tall sign both limits therefore stand near its middle. Any future layout that sets scripts beside a tall base has to place them by the height of that base.

## The bar of a root reaches the end of its content, and words keep the size of the text (2026-12-16)

- DOCUMENTED (the two issues of 2026-12-16 on the bar of a root and on `\lim`): one page of eight formulas was printed with `01b9451` and with `5eb06dd`. The owner said of the second: "looking good now".
- MEASURED (`MathRadicalBarTests`): the bar starts where the sign ends and ends at the right edge of the box, in both styles, for a letter, a sum, a fraction, a nested root and an empty root.
- MEASURED (`MathWordOperatorSizeTests`): in display style `\lim`, `\max`, `\min`, `\sup` and `\inf` with a limit are drawn at the size of the text, and the signs (`\sum`, `\int` and the others) at the display size.

## The sizes of fractions, roots and scripts are those of TeX (2026-12-16)

- DOCUMENTED: one page of eleven formulas and a line of inline ones was printed with `78cf966` and with `f919578`. Asked whether the new layout is good, the owner answered "yes".
- MEASURED (`MathStyleCascadeTests`, `MathStyleTableTests`): the parts of a displayed fraction are as large as the text, those of a fraction in a line are scripts, a root keeps the size of its content, scripts have two sizes, and superscripts stand lower in a cramped style.
- MEASURED (`MathTortureTests`): four of the 51 torture formulas changed with it, each with a fraction, a root or nested scripts. The limits of the integrals, the bar of a root and the words kept their approved look.
- Not part of the approval: the brackets around a tall fraction, which did not grow then (see the next entry), and the web pages, which were not looked at.

## Tall brackets are drawn with the forms of the font (2026-12-16)

- DOCUMENTED: one page of seven formulas and a line of inline ones was printed with `e089b5b` and with `01c79f1`. Asked "May the tall brackets look like sheet 2?", the owner answered: "very nice".
- MEASURED (`MathDelimiterSizeTests`, `MathStretchTests`, `MathGlyphBracketTests`): the brackets of `\left` and `\right` grow with their content by the rule of TeX; they, the fences of a matrix and `\big` to `\Bigg` take the tall forms of the font and stand centred on the axis; the limits of a tall bar stand at its ends.
- The question named the printed pages, the web pages and the playground. The sheet that was seen is the printed one.

## Landed without being seen: the sign of a root and the wide accents (2026-12-21)

- DOCUMENTED: the owner waived the drawn page and said to land both. This is no approval of the look: when a page with them is seen, the answer is written here.
- Before it, a root was drawn from lines and a wide hat was as narrow as an ordinary one (`c41e126`).
