# Why the last square makes you go around again

Imagine a token hidden on a circular board. You know the numbers on the board but cannot see where the token is. Button **A** moves it forward one square, wrapping round at the end. Button **B** moves an odd number back one square and leaves every even number alone.

You want a fixed sequence that guarantees the final position. A good way to test a sequence is to put a token on **every** square. Press the buttons for all of them at once. If they all finish together, the sequence works for any hidden start.

## Five squares and ten presses

The five squares are 0, 1, 2, 3, 4. Button B combines 0 with 1 and 2 with 3. Square 4 is special. It has no partner.

Try **BAB AAAA BAB**. In the table, a square is listed just once even if several tokens are there.

| Buttons just pressed | Occupied squares | What happened |
|---|---|---|
| None | 0, 1, 2, 3, 4 | All starts are possible. |
| B | 0, 2, 4 | Both pairs have merged. |
| A | 0, 1, 3 | The token on 4 has wrapped to 0. |
| B | 0, 2 | Tokens at 0 and 1 meet. |
| AAAA | 4, 1 | Four moves forward equal one move back. |
| B | 4, 0 | The token at 1 steps back. |
| A | 0, 1 | The token at 4 wraps. |
| B | 0 | Every token is together. |

That proves ten presses are enough. Why couldn't some clever sequence do it in nine? Watching the tokens move forward makes this tricky. The very first B merged two pairs at once. How many might a later B merge?

## Work backwards from the finish

Suppose the desired finish is 0 and the last button is B. Which squares could have reached 0? Exactly **0 and 1**. Shade both. If the previous button was A, which squares could have reached the shaded ones? Exactly **4 and 0**.

At each step we shade *all* squares that could lead to the finish using the part of the sequence we have read so far. A winning sequence eventually shades the entire board. Backwards A shifts the shading one square to the left. Backwards B checks every pair, shading both members if the even member was shaded and erasing both otherwise. It leaves the unpaired square alone.

Here is the entire reverse calculation for five. This word happens to read the same backwards. The method works for any word if we start with its last button.

| Reverse step | Shaded squares, in circular order | Size |
|---|---|---:|
| Start | 0 | 1 |
| B | 0, 1 | 2 |
| A | **4**, 0 | 2 |
| B | 4, 0, 1 | 3 |
| AAAA | 0, 1, 2 | 3 |
| B | 0, 1, 2, 3 | 4 |
| A | **4**, 0, 1, 2 | 4 |
| B | 4, 0, 1, 2, 3 | 5 |

Two things stand out. Each backward B gains only one square here. And 4 has to enter the shading twice.

## Why B cannot go faster

The shading is always one continuous stretch around the circle. For example, 4, 0, 1 is continuous on the five-square board. It starts as one square, and a backward A simply rotates it.

Now look at a backward B. A pair entirely inside or entirely outside the shading stays that way. Only a pair split by an edge can change. At the left edge an odd shaded square can be lost if its even partner is outside. At the right edge an even shaded square can bring in its odd partner. The unpaired square never changes during B. So the stretch stays continuous or disappears, and **only the right edge can add a square**. If all shading disappears, it can never return.

For a small example of a setback, try shading just 1 and 2 on a five-square board. Backward B changes that to 2 and 3. The left edge moves the wrong way for our trip round the board. If just 1 were shaded, B would erase it altogether.

Going from one shaded square to five needs at least four B presses. Going from one to seven needs at least six. On a board with $n$ squares we need at least $n-1$, even if the shading sometimes shrinks.

## Why the special square forces long trips

Immediately after a backward B the shading is made of complete pairs, plus possibly the special square. So an even size means the special square is absent, and an odd size means it is present. This rule is for the moment just after B. It need not hold after A.

The first time the shading reaches each new size, it has just grown by one using B. Thus the first time it reaches size 2, the special square is absent. The first time it reaches 3, the special square is present. The same happens going from 4 to 5, then 6 to 7, and so on. Even if a sequence loses squares and gains them back, it still has to pass all these first milestones.

Only a backward A can bring the special square in. The left edge has to move from 0 to the last square. **Once there, it cannot take a shortcut back to 0.** Backward B can sometimes move the left edge to the right, but only from an odd square. The last square on an odd-sized board is even. So B cannot push the edge across that join. A has to take it the long way round.

On five squares the first crossing costs at least one A. To cross again from there, the fastest possible trip for the left edge is

$$
 4\to3\to2\to1\to0\to4 .
$$

That costs five more A presses. Six A presses plus four B presses make **ten**, exactly the length of our word. Choosing a different finish only adds work before the first crossing.

## Seven squares and twenty-one presses

The pairs are now 0 with 1, 2 with 3, and 4 with 5. Square 6 is alone. The word **BAB AAAAAA BAB AAAAAA BAB** works. After the first BAB, the occupied squares are 0, 2, 4. Each six-A run followed by BAB moves each positive even position down by two and keeps 0 at 0. So the next group leaves 0, 2 and the last leaves just 0.

Read it backwards and watch the left edge. The rows show the first arrivals at each new size.

| First size | Shading | Is 6 included? | Total A | Total B |
|---:|---|---|---:|---:|
| 1 | 0 | No | 0 | 0 |
| 2 | 0, 1 | No | 0 | 1 |
| 3 | 6, 0, 1 | Yes | 1 | 2 |
| 4 | 0, 1, 2, 3 | No | 7 | 3 |
| 5 | 6, 0, 1, 2, 3 | Yes | 8 | 4 |
| 6 | 0, 1, 2, 3, 4, 5 | No | 14 | 5 |
| 7 | 6, 0, 1, 2, 3, 4, 5 | Yes | 15 | 6 |

Three entries of 6 are unavoidable. They cost at least $1+7+7=15$ A presses. Six B presses are also necessary. That makes **21**. There are actually four different winning sequences of length 21. The proof works without guessing which one is used.

## Any number of squares

If the board has $2m+1$ squares, it has $m$ pairs and one special square. The $m$ required crossings cost at least $1+(m-1)n$ rotations. Add the $n-1$ required compressions and we obtain

$$
 1+(m-1)n+(n-1)=mn=\frac{n(n-1)}{2}.
$$

The sequence with $m$ copies of BAB, separated by $n-1$ A presses, always meets this number. For the smallest board, three squares, BAB works by itself.

What if the board is even? Follow just the tokens starting at 0 and 2. As long as they are two squares apart, their numbers have the same parity, even across the join. A moves both, and B either moves both or moves neither. They stay two squares apart forever. So an even board of at least four squares can never be reset.
