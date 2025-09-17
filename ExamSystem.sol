// SPDX-License-Identifier: MIT
pragma solidity ^0.8.28;

contract ExamSystem {
    struct User {
        string email;
        bytes32 passwordHash;
        string role;  // "admin", "super", "teacher"
        string subject;
        bool isActive;
    }

    struct Request {
        uint256 id;
        string subject;
        address superintendent;
        bool isActive;
        uint256 createdAt;
        uint256 selectedPaperId;
    }

    struct Submission {
        uint256 requestId;
        address teacher;
        string ipfsHash;
        uint256 submittedAt;
    }

    address public admin;
    mapping(address => User) public users;
    mapping(uint256 => Request) public requests;
    mapping(uint256 => Submission[]) public submissions;
    uint256 public requestCount;

    event UserAdded(address indexed userAddress, string role, string subject);
    event RequestCreated(uint256 indexed requestId, string subject, address superintendent);
    event PaperSubmitted(uint256 indexed requestId, address teacher, string ipfsHash);
    event PaperSelected(uint256 indexed requestId, uint256 submissionIndex);

    modifier onlyAdmin() {
        require(msg.sender == admin, "Only admin can call this function");
        _;
    }

    modifier onlySuper() {
        require(keccak256(bytes(users[msg.sender].role)) == keccak256(bytes("super")), "Only superintendent can call");
        _;
    }

    modifier onlyTeacher() {
        require(keccak256(bytes(users[msg.sender].role)) == keccak256(bytes("teacher")), "Only teacher can call");
        _;
    }

    constructor() {
        admin = msg.sender;
    }

 function addUser(
    address _userAddress,
    string memory _email,
    string memory _password,
    string memory _role,
    string memory _subject
) public {
    require(_userAddress != address(0), "Invalid address");
    require(bytes(users[_userAddress].email).length == 0, "User already exists");
    
    users[_userAddress] = User({
        email: _email,
        passwordHash: keccak256(abi.encodePacked(_password)),
        role: _role,
        subject: _subject,
        isActive: true
    });

    emit UserAdded(_userAddress, _role, _subject);
}


function createRequest(string memory _subject) public {
    require(bytes(_subject).length > 0, "Subject required");
    
    uint256 requestId = requestCount++;
    requests[requestId] = Request({
        id: requestId,
        subject: _subject,
        superintendent: msg.sender,
        isActive: true,
        createdAt: block.timestamp,
        selectedPaperId: type(uint256).max
    });

    emit RequestCreated(requestId, _subject, msg.sender);
}

    function submitPaper(uint256 _requestId, string memory _ipfsHash) public onlyTeacher {
        require(requests[_requestId].isActive, "Invalid or inactive request");
        require(keccak256(bytes(users[msg.sender].subject)) == keccak256(bytes(requests[_requestId].subject)), "Subject mismatch");

        submissions[_requestId].push(Submission({
            requestId: _requestId,
            teacher: msg.sender,
            ipfsHash: _ipfsHash,
            submittedAt: block.timestamp
        }));

        emit PaperSubmitted(_requestId, msg.sender, _ipfsHash);
    }

 function selectRandomPaper(uint256 _requestId) public {
    Request storage request = requests[_requestId];
    require(request.superintendent == msg.sender, "Not the request creator");
    require(submissions[_requestId].length > 0, "No submissions");
    require(request.selectedPaperId == type(uint256).max, "Paper already selected");

    uint256 randomIndex = uint256(keccak256(abi.encodePacked(block.timestamp, msg.sender))) % submissions[_requestId].length;
    request.selectedPaperId = randomIndex;
    
    emit PaperSelected(_requestId, randomIndex);
}

    function getSubmissions(uint256 _requestId) public view returns (Submission[] memory) {
        return submissions[_requestId];
    }

    function getUserDetails(address _userAddress) public view returns (
        string memory email,
        string memory role,
        string memory subject,
        bool isActive
    ) {
        User memory user = users[_userAddress];
        return (user.email, user.role, user.subject, user.isActive);
    }
}