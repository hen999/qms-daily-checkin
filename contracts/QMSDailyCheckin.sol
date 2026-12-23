// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

/// @title QMS Daily Check-in
/// @notice A simple on-chain activity passport for QMS Testnet.
///         Any wallet can check in once per UTC day; the contract tracks
///         current streak, best streak and total check-ins per wallet.
///         No funds are held, no admin keys, no upgradeability.
contract QMSDailyCheckin {
    struct Profile {
        uint64 lastCheckinDay; // UTC day number of the last check-in
        uint32 currentStreak;
        uint32 bestStreak;
        uint32 totalCheckins;
    }

    mapping(address => Profile) public profiles;
    address[] public users;
    mapping(address => bool) private _known;

    event CheckedIn(address indexed user, uint64 indexed day, uint32 currentStreak, uint32 totalCheckins);

    error AlreadyCheckedInToday();

    /// @notice Current UTC day number (days since unix epoch).
    function today() public view returns (uint64) {
        return uint64(block.timestamp / 1 days);
    }

    /// @notice Check in for today. Reverts if this wallet already checked in today.
    function checkIn() external {
        uint64 day = today();
        Profile storage p = profiles[msg.sender];
        if (p.lastCheckinDay == day && p.totalCheckins > 0) revert AlreadyCheckedInToday();

        if (p.totalCheckins > 0 && p.lastCheckinDay == day - 1) {
            p.currentStreak += 1;
        } else {
            p.currentStreak = 1;
        }
        if (p.currentStreak > p.bestStreak) p.bestStreak = p.currentStreak;
        p.lastCheckinDay = day;
        p.totalCheckins += 1;

        if (!_known[msg.sender]) {
            _known[msg.sender] = true;
            users.push(msg.sender);
        }
        emit CheckedIn(msg.sender, day, p.currentStreak, p.totalCheckins);
    }

    /// @notice Full profile for a wallet, plus whether it can check in right now.
    function profileOf(address user)
        external
        view
        returns (uint64 lastCheckinDay, uint32 currentStreak, uint32 bestStreak, uint32 totalCheckins, bool canCheckIn)
    {
        Profile memory p = profiles[user];
        uint64 day = today();
        // A streak only counts as "current" if the last check-in was today or yesterday.
        uint32 live = (p.totalCheckins > 0 && p.lastCheckinDay >= day - 1) ? p.currentStreak : 0;
        return (p.lastCheckinDay, live, p.bestStreak, p.totalCheckins, p.totalCheckins == 0 || p.lastCheckinDay != day);
    }

    function userCount() external view returns (uint256) {
        return users.length;
    }

    /// @notice Page through registered users (for a simple leaderboard).
    function usersPage(uint256 offset, uint256 limit) external view returns (address[] memory page) {
        uint256 n = users.length;
        if (offset >= n) return new address[](0);
        uint256 end = offset + limit;
        if (end > n) end = n;
        page = new address[](end - offset);
        for (uint256 i = offset; i < end; i++) page[i - offset] = users[i];
    }
}
