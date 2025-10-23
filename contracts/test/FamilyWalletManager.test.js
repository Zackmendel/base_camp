const { expect } = require("chai");
const { ethers } = require("hardhat");

describe("FamilyWalletManager", function () {
  let owner, parent, child, newParent, other, spender;
  let usdc, manager;

  beforeEach(async function () {
    [owner, parent, child, newParent, other, spender] = await ethers.getSigners();

    // Deploy mock USDC
    const ERC20Mock = await ethers.getContractFactory("ERC20Mock");
    usdc = await ERC20Mock.deploy("MockUSDC", "USDC", parent.address, ethers.parseUnits("1000", 6));
    await usdc.waitForDeployment();

    // Deploy FamilyWalletManager
    const FamilyWalletManager = await ethers.getContractFactory("FamilyWalletManager");
    manager = await FamilyWalletManager.deploy(await usdc.getAddress());
    await manager.waitForDeployment();
  });

  it("should register and fund a child", async function () {
    await manager.connect(parent).registerChild(child.address);

    expect(await manager.isRegisteredChild(child.address)).to.equal(true);
    expect(await manager.getChildParent(child.address)).to.equal(parent.address);

    // Approve and fund
    await usdc.connect(parent).approve(await manager.getAddress(), ethers.parseUnits("100", 6));
    await expect(manager.connect(parent).fundChild(child.address, ethers.parseUnits("100", 6)))
      .to.emit(manager, "ChildFunded")
      .withArgs(parent.address, child.address, ethers.parseUnits("100", 6));

    const balance = await manager.getChildBalance(child.address);
    expect(balance).to.equal(ethers.parseUnits("100", 6));
  });

  it("should allow parent to set and get limits", async function () {
    await manager.connect(parent).registerChild(child.address);
    await manager.connect(parent).setLimits(child.address, 1000, 5000, 10000);
    const [daily, weekly, monthly] = await manager.getChildLimits(child.address);
    expect(daily).to.equal(1000);
    expect(weekly).to.equal(5000);
    expect(monthly).to.equal(10000);
  });

  it("should pause and unpause a child", async function () {
    await manager.connect(parent).registerChild(child.address);
    await manager.connect(parent).pauseChild(child.address, true);
    expect(await manager.isChildPaused(child.address)).to.equal(true);

    await manager.connect(parent).pauseChild(child.address, false);
    expect(await manager.isChildPaused(child.address)).to.equal(false);
  });

  it("should transfer a child to new parent", async function () {
    await manager.connect(parent).registerChild(child.address);
    await expect(manager.connect(parent).transferChildParent(child.address, newParent.address))
      .to.emit(manager, "ParentTransferred")
      .withArgs(parent.address, newParent.address, child.address);

    expect(await manager.getChildParent(child.address)).to.equal(newParent.address);
  });

  it("should allow parent to set authorized spender", async function () {
    await manager.connect(parent).registerChild(child.address);
    await expect(manager.connect(parent).setAuthorizedSpender(child.address, spender.address, true))
      .to.emit(manager, "AuthorizedSpenderSet")
      .withArgs(parent.address, child.address, spender.address, true);

    const auth = await manager.authorizedSpenders(child.address, spender.address);
    expect(auth).to.equal(true);
  });

  it("should unregister child with zero balance", async function () {
    await manager.connect(parent).registerChild(child.address);
    await expect(manager.connect(parent).unregisterChild(child.address))
      .to.emit(manager, "ChildUnregistered")
      .withArgs(parent.address, child.address);

    expect(await manager.isRegisteredChild(child.address)).to.equal(false);
  });

  it("should revert unregister if balance not zero", async function () {
    await manager.connect(parent).registerChild(child.address);
    await usdc.connect(parent).approve(await manager.getAddress(), ethers.parseUnits("10", 6));
    await manager.connect(parent).fundChild(child.address, ethers.parseUnits("10", 6));

    await expect(manager.connect(parent).unregisterChild(child.address)).to.be.revertedWith("balance not zero");
  });

  it("should allow admin to withdraw tokens", async function () {
    await manager.connect(parent).registerChild(child.address);
    await usdc.connect(parent).approve(await manager.getAddress(), ethers.parseUnits("20", 6));
    await manager.connect(parent).fundChild(child.address, ethers.parseUnits("20", 6));

    // Simulate admin withdraw (test only)
    await expect(manager.connect(owner).adminWithdraw(owner.address, ethers.parseUnits("1", 6)))
      .to.emit(manager, "AdminWithdraw");
  });
});
