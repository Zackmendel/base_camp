1. RUN:
    npx create-onchain@latest

    It will request for developer API key and project name. Run the next commands.....cd to project folder, npm install and npm run dev

2. Create .en.local file with the following variables:
    NEXT_PUBLIC_CDP_API_KEY="9cb16b2a-b52c-4abb-b2b6-e8ebd6fae091"
    NEXT_PUBLIC_ONCHAINKIT_PROJECT_NAME="your_project_name"
    NEXT_BASE_SEPOLIA_RPC_URL="https://sepolia.base.org"
    NEXT_PUBLIC_FAMILY_MANAGER_CONTRACT_ADDRESS="0xyour_deployed_contract"
    NEXT_PUBLIC_CHAIN_ID="84531"

    Always use NEXT_... for declaring variables since nextjs is being used.
3. Create wagmi.config.ts and go to wallets in base docs and copy code....edit as in this example 
