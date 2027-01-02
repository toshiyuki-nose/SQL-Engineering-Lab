# Course {{COURSE}} · Lesson {{LESSON}} — {{TOPIC}}

<!-- Link to ../courseNN_README.md and adjacent lessons. State the client, working directory, setup, changes and recovery. -->

**Goal** · Turn a buyer's request into a list that can be checked before an order is placed.

**Before starting** · You can read rows and select columns. Use the fictional data below. No connection is needed to plan the work. The companion SQL worksheet has separate spaces for both versions.

## 1. Read the ticket

> We place our weekly order tomorrow. Could you send me the books running low, with the most urgent ones first? — Maya, purchasing

What does “low” mean? Is an empty shelf included? Write two questions of your own before opening the reply.

<details>
<summary>Read Maya's reply</summary>

Include books with **fewer than 3** copies, including zero. Skip books whose stock has not been checked. Send one row per book with ID, title and stock. Show the lowest stock first. For ties, show the smaller ID first.

</details>

## 2. Inspect the input

Each ID identifies one book. STOCK is the number of copies. NULL means we do not know the count. It does not mean zero.

| BOOK_ID | TITLE | STOCK |
|---:|---|---:|
| 101 | Maps | 3 |
| 102 | Rivers | 2 |
| 103 | Stars | 0 |
| 104 | Clouds | NULL |
| 105 | Forests | 4 |
| 106 | Islands | 2 |

Write the output by hand before coding. Which book comes first? What happens to 101 and 104? Why are there two books with stock 2?

| Position | Book ID | Title | Stock | Reason for inclusion |
|---|---|---|---|---|
| 1 | … | … | … | … |

Add a row for each book you expect to see.

## 3. Implement version 1

In the worksheet, use the supplied input named sample_books. Write only the query that reads those rows. The input is a temporary name inside the query, so the exercise does not create or change a table.

For authorized practice, confirm SQL_LAB as the login and current schema, and FREEPDB1 as the PDB. Stop if any value differs. Use only the approved read-only statement. No setup or cleanup is required.

<details>
<summary>Hint 1 · Which rows belong?</summary>

Use WHERE to keep rows that meet the buyer's rule. Compare the values 2, 3 and 4 with the limit. A comparison with NULL is unknown, so it does not pass this filter.

</details>

<details>
<summary>Hint 2 · What if two books tie?</summary>

Use ORDER BY with two columns. Sort by urgency first and ID second.

</details>

## 4. Review version 1

Keep your first attempt. Record a mismatch before changing the query. A correct row count alone cannot tell you whether the right books were selected.

<details>
<summary>Check the expected output and one possible implementation</summary>

| BOOK_ID | TITLE | STOCK |
|---:|---|---:|
| 103 | Stars | 0 |
| 102 | Rivers | 2 |
| 106 | Islands | 2 |

Append this SELECT to the sample input in the worksheet.

```sql
SELECT
    book_id,
    title,
    stock
FROM sample_books
WHERE stock < 3
ORDER BY
    stock ASC,
    book_id ASC;
```

Book 101 is exactly at the limit. The buyer said “fewer than,” so it is excluded. Replacing unknown stock with zero would silently add book 104 to the order.

</details>

## 5. Handle a change request

> Our supplier now needs a longer lead time. Include books with exactly 3 copies too. Keep everything else the same.

Save version 1. Predict the one ID that should be added and its position. Write version 2 in the second worksheet section. Check that zero stock, unknown stock and ties still behave as promised.

<details>
<summary>Review the change after trying it</summary>

Change the condition to `WHERE stock <= 3`. Expected IDs in order are 103, 102, 106, 101. Book 105 remains above the limit. Book 104 still needs a stock check.

</details>

## 6. Test and hand off

A regression test checks that a change has not broken an earlier rule. For the final test, imagine book 103 now has unknown stock. Change only the fictional input for this test, never a shared table.

| Case | Predicted IDs in order | Observed IDs | Result and reason |
|---|---|---|---|
| Original request | … | Not run | … |
| Revised limit | … | Not run | … |
| Revised limit, book 103 now NULL | … | Not run | … |

<details>
<summary>Check the final test</summary>

Expect 102, 106, 101. Both unknown counts are excluded. A result starting with 103 suggests the original input was used or missing stock was treated as zero.

</details>

Write a short message to Maya. State what changed, which books still need a stock check and what you verified. For your reviewer, include one decision you made, one test that could catch a mistake and any checks you have not run. Label paper checks separately from database results.
