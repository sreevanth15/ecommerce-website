#!/bin/bash

# Quick Start Guide for E-Commerce Website
# This script helps you set up and run the application

echo "🛒 E-Commerce Website - Quick Start"
echo "===================================="
echo ""

# Check if Node.js is installed
if ! command -v node &> /dev/null; then
    echo "❌ Node.js is not installed. Please install Node.js first."
    echo "   Visit: https://nodejs.org/"
    exit 1
fi

echo "✓ Node.js $(node -v) detected"

# Check if MySQL is installed
if ! command -v mysql &> /dev/null; then
    echo "❌ MySQL is not installed. Please install MySQL first."
    echo "   Visit: https://dev.mysql.com/downloads/mysql/"
    exit 1
fi

echo "✓ MySQL detected"
echo ""

# Check if node_modules exists
if [ ! -d "node_modules" ]; then
    echo "📦 Installing dependencies..."
    npm install
    if [ $? -eq 0 ]; then
        echo "✓ Dependencies installed successfully"
    else
        echo "❌ Failed to install dependencies"
        exit 1
    fi
else
    echo "✓ Dependencies already installed"
fi

echo ""

# Check if .env exists
if [ ! -f ".env" ]; then
    echo "⚙️  Creating .env file..."
    cp .env.example .env
    echo "✓ .env file created"
    echo ""
    echo "⚠️  IMPORTANT: Please edit .env file with your MySQL credentials!"
    echo ""
    read -p "Press Enter to open .env file for editing (or Ctrl+C to skip)..."
    ${EDITOR:-nano} .env
else
    echo "✓ .env file already exists"
fi

echo ""
echo "📊 Database Setup"
echo "-----------------"
read -p "Do you want to set up the database now? (y/n): " setup_db

if [ "$setup_db" = "y" ] || [ "$setup_db" = "Y" ]; then
    ./setup.sh
fi

echo ""
echo "🚀 Starting the server..."
echo ""
echo "Choose mode:"
echo "1) Development (with auto-reload)"
echo "2) Production"
read -p "Enter choice (1 or 2): " mode

if [ "$mode" = "1" ]; then
    echo ""
    echo "Starting in development mode..."
    npm run dev
else
    echo ""
    echo "Starting in production mode..."
    npm start
fi
