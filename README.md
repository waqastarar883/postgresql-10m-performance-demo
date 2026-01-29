# 🚀 PostgreSQL Performance Case Study: Optimizing 10 Million Rows

This project demonstrates advanced **PostgreSQL performance tuning** techniques on a large-scale dataset.

A table with **10 million time-series records** was generated to simulate a production-grade logging system. By applying the correct indexing strategy and understanding PostgreSQL’s query planner behavior, query performance was improved by **~99.9%**.

---

## 📊 Benchmark Results

| Metric | Before Optimization | After Optimization | Improvement |
| :--- | :--- | :--- | :--- |
| **Execution Time** | 2,153 ms (2.1s) | 1.08 ms | **~2000× Faster** |
| **Scan Type** | Parallel Seq Scan | Bitmap Heap Scan (BRIN) | Efficient Access |
| **Disk Buffers Read** | ~200,000 | ~18 | **99.9% I/O Reduction** |

---

![Benchmark Results](screenshots/benchmark.png)

## 📉 The Problem (The “Slow” Query)

Querying logs for the **last 7 days** on a 10M-row table caused PostgreSQL to perform a **Sequential Scan**.

Even with parallel workers, PostgreSQL had to read **189,877 disk pages** to find the relevant rows.

**EXPLAIN ANALYZE (Before Optimization):**

Execution Time: 2153.088 ms

Buffers: shared hit=15857 read=189877

---

**Before Optimization**
![Before Optimization](screenshots/before_optimization.png)

## 🛠 The Solution (BRIN Indexing)

Since log data is **time-series** in nature (append-only and naturally ordered), a traditional B-Tree index has a high storage and maintenance cost.

A **BRIN (Block Range INdex)** was implemented on the `created_at` column.

### Why BRIN?

- Extremely small index size
- Optimized for large, naturally ordered datasets
- Stores min/max values per block range instead of row pointers

**Important Considerations:**
- BRIN relies on **physical correlation**
- Random inserts reduce effectiveness
- Data was inserted sequentially to maintain high correlation

### SQL Implementation

```sql
CREATE INDEX idx_logs_brin_date
ON app_logs
USING BRIN (created_at);

VACUUM ANALYZE app_logs;
```

### 📈 The Result (The “Fast” Query)

After optimization, PostgreSQL’s query planner switched to a **Bitmap Heap Scan using the BRIN index.**

### EXPLAIN ANALYZE (After Optimization):
```
Execution Time: 1.087 ms

Buffers: shared hit=55 read=4
```
- Only ~18 lossy blocks accessed

- Near-zero disk I/O

- Sub-millisecond execution time

**After Optimization**
![Before Optimization](screenshots/after_optimization.png)


### 🧪 How to Reproduce

**1.** Clone the repository
```
git clone https://github.com/waqastarar883/postgresql-10m-performance-demo.git
cd postgresql-10m-performance-demo
```

**2.** Generate the dataset

**3.** Run ```setup.sql```

**4.** Creates 10 million records

**5.** Run the benchmark

**6.** Execute ```analysis.sql```

### 📂 Repository Structure
```
.
├── setup.sql
├── analysis.sql
├── screenshots/
│   ├── before_optimization.png
│   └── after_optimization.png
│   └── benchmark.png
└── README.md
```

### 🧠 Key Takeaways

- Sequential scans are expensive on large tables

- BRIN indexes excel for time-series data

- Physical ordering directly impacts BRIN performance

- Massive gains can be achieved with minimal index overhead

### 👨‍💻 About the Author

**Waqas Ahmad**

Senior PostgreSQL Architect & Backend Engineer

Specializing in High-Scale Database Optimization, AWS RDS, and NestJS Architecture.

🌐 [Visit my Portfolio](https://waqasdb.com) | 📧 [Contact Me](mailto:consulting@waqasdb.com)


### ⭐ Final Notes

This is a real-world PostgreSQL performance case study focused on practical optimization techniques for large-scale systems.