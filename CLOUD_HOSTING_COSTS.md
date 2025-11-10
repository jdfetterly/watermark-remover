# Sweeta Watermark Remover - Cloud Hosting Cost Analysis

## Executive Summary

The cost to host this depends heavily on **usage patterns** and **which platform** you choose.

| Scenario | Lowest Cost | Recommended | Highest Cost |
|----------|------------|-------------|------------|
| **5 videos/month** | $0-5 (free tier) | GCP Cloud Run | $50 |
| **50 videos/month** | $10-15 | GCP Cloud Run | $100+ |
| **500 videos/month** | $50-100 | GCP Cloud Run or AWS | $300+ |
| **Always-on service** | $25-50/month | DigitalOcean | $200+ |

---

## Key Factors Affecting Cost

### 1. Processing Time
**Variable:** Depends on video length and quality
- 30-second HD video: ~5 minutes processing
- 1-minute 4K video: ~15 minutes processing
- **Cost scales directly with compute time**

### 2. Storage
**Two types:**
- **Temporary storage:** During processing (small)
- **Final storage:** Keeping processed videos (large)

### 3. Traffic
- **Data transfer out (downloads):** Most expensive
- **Data transfer in (uploads):** Usually free or cheap
- **Within same region:** Often free or cheaper

### 4. Concurrency
- Can one user process at a time (sequential)
- Multiple users simultaneously (requires more resources)

---

## Platform Comparison

### 🥇 Option 1: Google Cloud Run (RECOMMENDED)

**Best for:** This use case (batch processing, variable workloads)

#### Pricing Model
- **Compute:** $0.00002400 per vCPU-second
- **Memory:** $0.0000050 per GB-second  
- **Requests:** $0.40 per 1 million requests (essentially free)
- **Free tier:** 2 million vCPU-seconds/month (~$48 value)

#### Cost Scenarios

**Scenario A: Light Use (5 videos/month, 1 min each)**
```
Processing time: 5 videos × 5 mins × 2 vCPU × 60 sec = 3,000 vCPU-seconds
Memory: 5 videos × 5 mins × 2GB × 60 sec = 3,000 GB-seconds

Compute: 3,000 × $0.000024 = $0.072
Memory: 3,000 × $0.000005 = $0.015
Storage (if keeping results): 5 videos × 200MB = ~$1 (if using Cloud Storage)
Total: ~$1.10/month
Free tier covers: YES ✅
**Actual cost: $0**
```

**Scenario B: Medium Use (50 videos/month, 1 min each)**
```
Processing time: 50 × 5 mins × 2 vCPU × 60 sec = 30,000 vCPU-seconds
Memory: 50 × 5 mins × 2GB × 60 sec = 30,000 GB-seconds

Compute: 30,000 × $0.000024 = $0.72
Memory: 30,000 × $0.000005 = $0.15
Storage: 50 × 200MB × $0.020/GB = $0.20
Total: ~$1.07/month
Free tier covers: YES ✅
**Actual cost: $0**
```

**Scenario C: Heavy Use (500 videos/month, 2 mins each)**
```
Processing time: 500 × 10 mins × 2 vCPU × 60 sec = 600,000 vCPU-seconds
Memory: 500 × 10 mins × 2GB × 60 sec = 600,000 GB-seconds

Compute: 600,000 × $0.000024 = $14.40
Memory: 600,000 × $0.000005 = $3.00
Storage: 500 × 400MB × $0.020/GB = $4.00
Total: ~$21.40/month
Free tier covers: Some ✅
**Actual cost: ~$15-20/month**
```

**Scenario D: Very Heavy Use (2000 videos/month, 2 mins each)**
```
Processing time: 2000 × 10 mins × 2 vCPU × 60 sec = 2,400,000 vCPU-seconds
Compute: 2,400,000 × $0.000024 = $57.60
Memory: (2,400,000 × $0.000005) = $12.00
Storage: 2000 × 400MB × $0.020/GB = $16.00
Total: ~$85.60/month
**Actual cost: ~$85-90/month**
```

#### Advantages
✅ **Free tier very generous** (~$48/month credit)  
✅ **Pay only for actual processing** (perfect for batch jobs)  
✅ **Auto-scaling** (0 → thousands of instances)  
✅ **Simple deployment** (Docker → Cloud Run in minutes)  
✅ **No infrastructure management** (fully serverless)  

#### Disadvantages
❌ **Cold start** (~5-10 seconds first request after idle)  
❌ **Max 60-minute timeout** (not suitable for very long videos >60 mins)  
❌ **Memory intensive** (M4 Pro at home has 48GB; Cloud Run max is 8GB per instance)  

#### Data Transfer Costs
- Upload to bucket: **FREE**
- Download from bucket: **$0.12 per GB** (in US)
- Same region transfer: **FREE**

---

### 🥈 Option 2: AWS Lambda + S3

**Best for:** Serverless, integration with AWS ecosystem

#### Pricing Model
- **Lambda compute:** $0.0000166667 per GB-second
- **S3 storage:** $0.023 per GB/month
- **Data transfer out:** $0.09 per GB
- **Free tier:** 400,000 GB-seconds/month

#### Cost Example: 50 videos/month (1 min each)
```
Processing: 50 × 5 mins × 2GB × 60 sec = 30,000 GB-seconds
Lambda: 30,000 × $0.0000166667 = $0.50

Storage temp: ~100MB × $0.023 = ~$0.002
Final storage: 50 × 200MB = 10GB × $0.023 = $0.23

Download: 10GB × $0.09 = $0.90
Total: ~$1.65/month
Free tier covers: YES ✅
**Actual cost: $0**
```

#### Cost Example: 500 videos/month (2 mins each)
```
Lambda: 600,000 GB-seconds × $0.0000166667 = $10.00
Storage: 100GB × $0.023 = $2.30
Transfer out: 100GB × $0.09 = $9.00
Total: ~$21.30/month
**Actual cost: ~$10-15/month**
```

#### Advantages
✅ **Very cheap for light loads**  
✅ **Generous free tier**  
✅ **Easy integration with AWS services**  
✅ **Good for on-demand processing**  

#### Disadvantages
❌ **More complex setup** (Lambda + S3 + IAM roles)  
❌ **15-minute max timeout** (shorter than Cloud Run!)  
❌ **Harder to deploy Docker** (not as direct as Cloud Run)  
❌ **Data transfer costs add up** (S3 egress expensive)  

---

### 🥉 Option 3: Render (You Already Use It)

**Best for:** Simple setup, already familiar with platform

#### Pricing Model
- **Web Services:** $7-270/month depending on plan
- **Background Workers:** $25/month + compute
- **Disk:** $10 per 10GB/month
- **Free tier:** Limited (spins down after 15 mins idle)

#### Cost Example: Small Dedicated Instance
```
Background Worker (for processing): $25/month
Disk (100GB for videos): $100/month
Bandwidth (if heavy): $20-50/month
Total: $145-175/month
**No free tier credit**
```

#### Cost Example: Efficient Setup (with separate storage)
```
Web API (Starter): $7/month
External storage (S3/Google): $5-10/month
Total: $12-17/month (depending on storage use)
```

#### Advantages
✅ **You already know how to use it**  
✅ **Simple deployment process**  
✅ **Decent documentation**  
✅ **Good for always-on services**  

#### Disadvantages
❌ **More expensive than alternatives for this workload**  
❌ **Not as pay-per-use** (monthly minimum)  
❌ **Overkill for batch processing**  
❌ **Docker support but less optimized than GCP**  

---

### 📦 Option 4: DigitalOcean App Platform

**Best for:** Balance of price and ease

#### Pricing Model
- **Basic Container:** $5-12/month
- **Professional Container:** $25/month+
- **Volume Storage:** $5 per 100GB/month
- **Bandwidth:** First 250GB free, then $0.02/GB

#### Cost Example: Professional Setup
```
Container (2GB RAM): $25/month
Volume (100GB): $5/month
Total: $30/month (plus bandwidth)
```

#### Advantages
✅ **Simple app deployment**  
✅ **Reasonable pricing**  
✅ **Good documentation**  
✅ **Volume/storage bundled**  

#### Disadvantages
❌ **Not as cheap as GCP/Lambda**  
❌ **Less sophisticated auto-scaling**  
❌ **Still paying even during idle time**  

---

### 💰 Option 5: AWS ECS Fargate (Always-On)

**Best for:** Production service running continuously

#### Pricing Model
- **vCPU:** $0.04048 per hour (2 vCPU = $0.08096/hour)
- **Memory:** $0.004445 per GB-hour (2GB = $0.008890/hour)
- **Total per hour:** ~$0.09/hour
- **Per month (730 hours):** ~$66/month

#### Cost Example: 2 vCPU, 2GB RAM, Always-On
```
Compute: 730 hours × $0.09 = $65.70/month
Storage: 100GB × $0.023 = $2.30/month
Bandwidth: Variable, $0.09/GB out
Total baseline: ~$68/month (regardless of usage!)
```

#### Advantages
✅ **Predictable costs**  
✅ **Always responsive** (no cold start)  
✅ **Good for high-traffic services**  

#### Disadvantages
❌ **Expensive for low usage**  
❌ **Paying for idle time**  
❌ **Overkill for batch processing**  

---

## Detailed Cost Comparison Table

| Platform | Light (5/mo) | Medium (50/mo) | Heavy (500/mo) | Very Heavy (2000/mo) |
|----------|-------------|----------------|----------------|----------------------|
| **GCP Cloud Run** | $0* | $0* | ~$20 | ~$85 |
| **AWS Lambda** | $0* | $0* | ~$15 | ~$60 |
| **AWS Fargate (24/7)** | ~$66 | ~$66 | ~$66 | ~$66 |
| **DigitalOcean** | ~$30 | ~$30 | ~$30 | ~$50** |
| **Render** | ~$35 | ~$35 | ~$50 | ~$150 |
| **Azure Container Instances** | ~$15 | ~$20 | ~$40 | ~$100 |

*Free tier covers it  
**May need upgrade for higher volume

---

## Storage Costs Breakdown

### If You Keep All Processed Videos

**Scenario: 500 videos/month (avg 400MB each)**
```
Monthly growth: 200GB
Annual storage: 2.4TB

GCP Cloud Storage:
- First 1TB: $0.020/GB = $20/month
- Over 1TB: $0.016/GB = additional
- Total: ~$25-40/month

AWS S3 Standard:
- $0.023/GB = ~$26/month

Azure Blob Storage:
- Hot: $0.0184/GB = ~$21/month
- Cool: $0.01/GB = ~$11/month (slower access)

DigitalOcean Spaces:
- $5/month for 250GB (then $0.02/GB over)
```

### If You Delete Videos After Download

**Cost:** Just temporary storage during processing (~$1-5/month)

---

## My Recommendations

### 🎯 For Your Specific Use Case

Given that you're planning a web service within a month and want optimal pricing:

#### **Best Choice: Google Cloud Run** ⭐⭐⭐

**Why:**
1. **Free tier covers low usage** (saves you money during initial launch)
2. **Pay only for processing time** (perfect for batch jobs)
3. **Auto-scales** (can handle sudden spikes)
4. **Docker deployment** (same container you built locally)
5. **Very competitive pricing** at scale

**Monthly costs:**
- Startup: $0-5/month (free tier)
- Growing: $10-50/month (scale gradually)
- Mature: $50-200/month (depending on usage)

**Setup effort:** 30 minutes

---

#### **Alternative: AWS Lambda** ⭐⭐

**Why:**
1. **Cheapest at scale** (slightly cheaper than GCP)
2. **Extremely generous free tier**
3. **Industry standard**

**Downsides:**
- Slightly more complex setup
- 15-minute timeout (may not work for very long videos)

**Monthly costs:** Same as GCP, slightly cheaper at high volume

---

#### **Avoid: Render (for now)** ⚠️

**Why it's not ideal:**
1. **Minimum $25-35/month** even with light usage
2. **Not designed for batch processing**
3. **Always-on model wastes money during idle periods**

**Better in 1-2 years** when:
- You have steady, consistent traffic
- You need advanced features
- You want to keep everything in one place

---

## Cost Estimation for Your Scenario

### Most Likely: Medium Usage (50-200 videos/month)

```
GCP Cloud Run:
├── First month: $0 (free tier)
├── Months 2-12: $2-15/month
└── Year 1 total: ~$50-100

AWS Lambda:
├── First month: $0 (free tier)
├── Months 2-12: $1-12/month
└── Year 1 total: ~$40-80

Render:
├── Per month: $25-50/month
└── Year 1 total: $300-600

Savings with GCP vs Render: ~$250-500/year
```

---

## Growth Projection

### If successful and usage grows:

```
Year 1: 100 videos/month → $10/month
Year 2: 500 videos/month → $50/month
Year 3: 2000 videos/month → $150/month
Year 5: 10000 videos/month → $500+/month

At this point, consider:
- Caching strategies
- Pricing model (charge users for processing)
- Infrastructure optimization
```

---

## What's NOT Included in These Estimates

⚠️ **Custom domain:** ~$10-15/year  
⚠️ **SSL certificate:** Often free (LetsEncrypt)  
⚠️ **CDN for serving videos:** +$5-50/month  
⚠️ **Database for tracking:** +$10-50/month  
⚠️ **Monitoring/logging:** +$0-20/month  
⚠️ **Custom API service:** Not needed for batch job  

---

## Total Estimated Monthly Cost (Year 1)

### Minimal Setup (no bells and whistles)

| Cost Item | GCP Cloud Run | AWS Lambda | Render |
|-----------|--------------|-----------|--------|
| Compute | $0-20 | $0-20 | $35 |
| Storage | $2-10 | $2-10 | $10-20 |
| Domain | ~$1 | ~$1 | ~$1 |
| **Total** | **$2-31** | **$2-31** | **$46-56** |

---

## Implementation Cost Estimate

| Task | Effort | Cost |
|------|--------|------|
| Add API wrapper (FastAPI) | 3-4 hours | $0 |
| Deploy to GCP Cloud Run | 30 mins | $0 |
| Set up domain/SSL | 30 mins | $0 |
| Configure auto-scaling | 1 hour | $0 |
| **Total** | **5 hours** | **$0** |

---

## My Action Plan

### Week 1: Build Locally (You are here)
- ✅ Set up Docker locally
- ✅ Test processing capability
- ✅ Document performance

### Week 2: Prepare for Web
- Create FastAPI wrapper
- Prepare Docker for web deployment
- Choose GCP Cloud Run platform

### Week 3: Deploy
- Deploy to GCP Cloud Run
- Set up custom domain
- Test end-to-end

### Week 4: Launch
- Publish website
- Monitor performance
- Optimize costs

---

## Questions for Final Decision

1. **How many videos/month do you expect initially?** (5-10? 50-100?)
2. **Will you keep processed videos or delete after download?** (affects storage cost)
3. **Do you want monthly cost predictability?** (GCP varies; Render is fixed)
4. **Do you want fastest time to launch?** (GCP quickest)
5. **Will you charge users for processing?** (affects ROI)

---

## Recommendation Summary

```
╔════════════════════════════════════════════════════════════════╗
║                     RECOMMENDED PATH                           ║
╠════════════════════════════════════════════════════════════════╣
║                                                                ║
║  Platform: Google Cloud Run                                   ║
║  Cost: $0-20/month (Year 1)                                   ║
║  Setup Time: 5-6 hours total (including API wrapper)         ║
║  Timeline: Ready to launch in 2-3 weeks                       ║
║                                                                ║
║  Why: Perfect for batch processing, free tier covers low      ║
║  usage, scales automatically, Docker-native deployment        ║
║                                                                ║
║  Alternative if you need more always-on: AWS Lambda           ║
║  (Same price, slightly more complex)                          ║
║                                                                ║
╚════════════════════════════════════════════════════════════════╝
```

---

## Next Steps

1. **Approve GCP Cloud Run** as hosting platform (or suggest alternative)
2. **Update DETAILED_TASKS.md** to include web API and deployment steps
3. **Begin implementation:**
   - Build Docker image locally
   - Create FastAPI wrapper
   - Deploy to GCP Cloud Run
   - Set up domain

Would you like me to proceed with GCP Cloud Run, or would you prefer a different platform?

