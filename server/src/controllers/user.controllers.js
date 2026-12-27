import User from "../models/users.models.js"
import bcrypt from "bcryptjs";

export const approveUser = async (req, res) => {
    try {
      const {id} = req.params;
      
      const user = await User.findById(id);
      if(!user){
        return res.status(404).json({
            success:false,
            message:"User not found"
        })
      }
      
      user.isApproved = true;
      await user.save();

    //   const user = await User.findByIdAndUpdate(
    //     id,
    //     { isApproved: true },
    //     { new: true },
    //   );

    //   if (!user) {
    //     return res.status(404).json({
    //       message: "User not found",
    //     });
    //   }

      res.status(200).json({
        success:true,
        message:"User approved successfully"
      })
    } catch (error) {
       console.error(error);
       res.status(500).json({
        success:true,
        message:"Server Error",
        error:error.message
       }) 
    }
}

export const getAllUsers = async (req, res) => {
  try {
   // server/src/controllers/user.controllers.js
const users = await User.find({}).select("-password").sort({createdAt:-1});

    if(!users.length){
      return res.status(404).json({
        success:false,
        message:"No user found"
      })
    }

    return res.status(200).json({
      success:true,
      message:"User fetch successfully",
      data:users
    })

  } catch (error) {
    console.error(error)
    res.status(500).json({
      success:false,
      message:"Server error",
      error:error.message
    })
  }
}

export const deleteUser = async (req, res)=>{
  try {
    const {id} = req.params;

    const deleteUser = await User.findByIdAndDelete(id);
    if(!deleteUser){
      return res.status(404).json({
        success:false,
        message:"No user found"
      })
    }

    res.status(200).json({
      success:true,
      message:"User deleted successfully"
    })
  } catch (error) {
    console.log(error);
    res.status(500).json({
      success:false,
      message:"Server error"
    })
  }
}
export const updateProfile = async (req, res) => {
  try {
    // only these fields, so nobody can change their role or approval
    const updates = {};
    for (const key of ["name", "phone", "roomNumber", "hostelBlock"]) {
      const value = req.body?.[key];
      if (typeof value === "string" && value.trim()) updates[key] = value.trim();
    }
    if (Object.keys(updates).length === 0) {
      return res.status(400).json({ message: "Nothing to update" });
    }

    // req.user.id comes from the token, so users can only edit themselves
    const user = await User.findByIdAndUpdate(req.user.id, updates, {
      returnDocument: "after",
      runValidators: true,
    });
    if (!user) return res.status(404).json({ message: "User not found" });

    const { _id, name, email, role, rollNo, phone, roomNumber, hostelBlock, isApproved } = user;
    res.status(200).json({
      message: "Profile updated",
      user: { id: _id, name, email, role, rollNo, phone, roomNumber, hostelBlock, isApproved },
    });
  } catch (error) {
    console.error(error);
    res.status(500).json({ message: "Server error" });
  }
};

export const changePassword = async (req, res) => {
  try {
    const { currentPassword, newPassword } = req.body ?? {};
    if (!currentPassword || !newPassword || newPassword.length < 6) {
      return res.status(400).json({ message: "New password needs at least 6 characters" });
    }

    const user = await User.findById(req.user.id);
    if (!user) return res.status(404).json({ message: "User not found" });

    const isMatch = await bcrypt.compare(currentPassword, user.password);
    if (!isMatch) {
      return res.status(400).json({ message: "Current password is wrong" });
    }

    user.password = await bcrypt.hash(newPassword, 10);
    await user.save();
    res.status(200).json({ message: "Password changed" });
  } catch (error) {
    console.error(error);
    res.status(500).json({ message: "Server error" });
  }
};