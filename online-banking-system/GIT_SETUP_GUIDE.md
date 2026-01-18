# Git Setup Guide for Online Banking System

## Prerequisites
✅ Git is installed
⚠️ **IMPORTANT**: Close and reopen your PowerShell/Terminal for Git to be recognized

---

## Step-by-Step Guide

### Step 1: Configure Git (First Time Only)

Open a **NEW** PowerShell window and run:

```bash
# Set your name
git config --global user.name "Your Name"

# Set your email (use your GitHub/GitLab email)
git config --global user.email "your.email@example.com"

# Verify configuration
git config --list
```

---

### Step 2: Navigate to Your Project

```bash
cd f:\Interview-Preparation\online-banking-system
```

---

### Step 3: Initialize Git Repository

```bash
git init
```

Expected output: `Initialized empty Git repository in f:/Interview-Preparation/online-banking-system/.git/`

---

### Step 4: Check Status

```bash
git status
```

This will show all untracked files in your project.

---

### Step 5: Add Files to Staging Area

```bash
# Add all files
git add .

# Or add specific files
git add <filename>
```

---

### Step 6: Create Your First Commit

```bash
git commit -m "Initial commit: Online Banking System microservices"
```

---

### Step 7: Create Remote Repository

Choose one platform and create a new repository:

#### Option A: GitHub
1. Go to: https://github.com/new
2. Repository name: `online-banking-system`
3. Description: `Microservices-based online banking system with Spring Boot`
4. Choose **Public** or **Private**
5. **DO NOT** initialize with README, .gitignore, or license
6. Click **"Create repository"**

#### Option B: GitLab
1. Go to: https://gitlab.com/projects/new
2. Follow similar steps as GitHub

#### Option C: Bitbucket
1. Go to: https://bitbucket.org/repo/create
2. Follow similar steps as GitHub

---

### Step 8: Link Local Repository to Remote

After creating the remote repository, copy the repository URL and run:

```bash
# Add remote origin
git remote add origin <your-repository-url>

# Example for GitHub:
git remote add origin https://github.com/yourusername/online-banking-system.git

# Verify remote
git remote -v
```

---

### Step 9: Rename Branch to 'main' (Optional but Recommended)

```bash
git branch -M main
```

---

### Step 10: Push Your Code

```bash
# First push (sets upstream)
git push -u origin main

# You may be prompted to authenticate with GitHub/GitLab
```

---

### Step 11: Verify

Visit your repository URL on GitHub/GitLab/Bitbucket to confirm the code is uploaded.

---

## Future Workflow (Daily Use)

After initial setup, use this workflow for changes:

```bash
# 1. Check what changed
git status

# 2. Add changes
git add .

# 3. Commit with a meaningful message
git commit -m "Add feature: description of changes"

# 4. Push to remote
git push

# 5. Pull latest changes (if working in a team)
git pull
```

---

## Common Git Commands

```bash
# View commit history
git log

# View commit history (compact)
git log --oneline

# View changes before staging
git diff

# View changes after staging
git diff --staged

# Undo changes in working directory
git checkout -- <filename>

# Unstage files
git reset HEAD <filename>

# View remote repositories
git remote -v

# Create a new branch
git branch <branch-name>

# Switch to a branch
git checkout <branch-name>

# Create and switch to new branch
git checkout -b <branch-name>

# Merge branch into current branch
git merge <branch-name>

# Delete a branch
git branch -d <branch-name>
```

---

## Troubleshooting

### Git not recognized
- **Solution**: Close and reopen your terminal/PowerShell
- If still not working, restart your computer

### Authentication Issues
- GitHub now requires **Personal Access Token** instead of password
- Generate token at: https://github.com/settings/tokens
- Use token as password when prompted

### Push Rejected
- **Solution**: Pull first, then push
```bash
git pull origin main --rebase
git push origin main
```

---

## Project Structure

Your online banking system includes:
- `api-gateway/` - API Gateway service
- `user-service/` - User management service
- `account-service/` - Account management service
- `transaction-service/` - Transaction processing service
- `notification-service/` - Notification service
- `eureka-server/` - Service discovery server

All microservices will be tracked and versioned together in this repository.

---

## Best Practices

1. **Commit Often**: Make small, focused commits
2. **Write Clear Messages**: Use descriptive commit messages
3. **Use Branches**: Create feature branches for new features
4. **Pull Before Push**: Always pull latest changes before pushing
5. **Review Changes**: Use `git status` and `git diff` before committing
6. **.gitignore**: Never commit sensitive data (passwords, API keys)

---

## Next Steps

1. ✅ Close and reopen your terminal
2. ✅ Configure Git with your name and email
3. ✅ Initialize repository (`git init`)
4. ✅ Add files (`git add .`)
5. ✅ Commit (`git commit -m "Initial commit"`)
6. ✅ Create remote repository on GitHub/GitLab
7. ✅ Link remote (`git remote add origin <url>`)
8. ✅ Push code (`git push -u origin main`)

---

**Good luck! 🚀**
