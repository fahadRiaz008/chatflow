import 'package:chatflow/utils/Appcolors/AppColors.dart';
import 'package:chatflow/utils/CustomWidgets/custom_text_form_field.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class Chatscreen extends StatelessWidget {
   Chatscreen({super.key, required this.uid, required this.name, required this.email});
  // final firestore = FirebaseFirestore.instance.collection('users').
  final String uid;
  final String name;
  final String email;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColors.primary,
        // StreamBuilder(stream: stream, builder: builder)
        title: Row(
          children: [
            
            CircleAvatar(
              radius: 18,
              backgroundColor: Colors.white,
              child: Icon(Icons.person),
            ),
            SizedBox(width: 8),
            Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  "Online",
                  style: TextStyle(color: Colors.white70, fontSize: 12),
                ),
              ],
            ),
          ],
        ),
        centerTitle: true,
        iconTheme: IconThemeData(color: Colors.white),
        actions: [
          IconButton(
            icon: Icon(Icons.video_call),
            onPressed: () {
              // Handle notifications action
            },
          ),
          IconButton(
            icon: Icon(Icons.call),
            onPressed: () {
              // Handle notifications action
            },
          ),
PopupMenuButton<String>(
            icon: const Icon(Icons.more_vert, color: Colors.white),

            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),

            elevation: 8,

            position: PopupMenuPosition.under,

            onSelected: (value) {
              if (value == 'view_contact') {
                print("View Contact");
              } else if (value == 'search') {
                print("Search");
              } else if (value == 'wallpaper') {
                print("Chat Wallpaper");
              } else if (value == 'clear_chat') {
                print("Clear Chat");
              } else if (value == 'block') {
                print("Block User");
              }
            },

            itemBuilder: (context) => [
              PopupMenuItem(
                value: 'view_contact',
                child: Row(
                  children: [
                    Icon(
                      Icons.person_outline_rounded,
                      size: 21,
                      color: Colors.grey.shade700,
                    ),
                    const SizedBox(width: 12),
                    const Text(
                      "View Contact",
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),

              PopupMenuItem(
                value: 'search',
                child: Row(
                  children: [
                    Icon(
                      Icons.search_rounded,
                      size: 21,
                      color: Colors.grey.shade700,
                    ),
                    const SizedBox(width: 12),
                    const Text(
                      "Search",
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),

              PopupMenuItem(
                value: 'wallpaper',
                child: Row(
                  children: [
                    Icon(
                      Icons.wallpaper_rounded,
                      size: 21,
                      color: Colors.grey.shade700,
                    ),
                    const SizedBox(width: 12),
                    const Text(
                      "Chat Wallpaper",
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),

              PopupMenuItem(
                value: 'clear_chat',
                child: Row(
                  children: [
                    Icon(
                      Icons.delete_outline_rounded,
                      size: 21,
                      color: Colors.red.shade400,
                    ),
                    const SizedBox(width: 12),
                    Text(
                      "Clear Chat",
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                        color: Colors.red.shade400,
                      ),
                    ),
                  ],
                ),
              ),

              PopupMenuItem(
                value: 'block',
                child: Row(
                  children: [
                    Icon(
                      Icons.block_rounded,
                      size: 21,
                      color: Colors.red.shade600,
                    ),
                    const SizedBox(width: 12),
                    Text(
                      "Block",
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                        color: Colors.red.shade600,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          )
        ],
      ),
      body: Container(
        height: double.infinity,
        width: double.infinity,
         decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color.fromARGB(255, 253, 253, 255),Color.fromARGB(255, 45, 216, 247),
              Color.fromARGB(255, 45, 216, 247),
              Color.fromARGB(255, 253, 253, 255),
            ],
          ),
        ),
        child: Column(
          children: [
            Expanded(
              child: ListView.builder(
                itemBuilder: (context, index) {
                  return Column(
                    children: [
                      Align(
                    alignment: Alignment.centerLeft,
                    child: Card(
                      color: AppColors.primary,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(15),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(10),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Text(
                              "Hello",
                              style: TextStyle(color: Colors.white, fontSize: 16),
                            ),
        
                            const SizedBox(width: 8),
        
                            const Text(
                              "10:34 PM",
                              style: TextStyle(
                                color: Colors.white70,
                                fontSize: 10,
                              ),
                            ),
                             SizedBox(width: 4),
                                Icon(
                                  Icons.done_all,
                                  size: 15,
                                  color: Colors.blueAccent,
                                ),
        
                          ],
                        ),
                      ),
                    ),
                  ),
        
                  SizedBox(height: 10,),
                  Align(
                    alignment: Alignment.centerRight,
                    child: Card(
                      color: AppColors.secondary,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(15),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(10),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Text(
                              "How Are You?",
                              style: TextStyle(color: Colors.white, fontSize: 16),
                            ),
        
                            const SizedBox(width: 8),
        
                            const Text(
                              "10:35 PM",
                              style: TextStyle(
                                color: Colors.white70,
                                fontSize: 10,
                              ),
                            ),
                            
                          ],
                        ),
                      ),
                    ),
                  ),
                    ],
                  ) ;
                  
                },
              ),
            ),
           Padding(
             padding: const EdgeInsets.all(8.0),
             child: Row(
              children: [
             
                Expanded(child: TextFormField(
        
                  decoration: InputDecoration(
                        hintText: "Type a Massage.....",
                        prefixIcon: IconButton(onPressed: (){}, icon: Icon(Icons.attach_file, color: Colors.grey)),
                        suffixIcon: Row(
                          mainAxisSize: MainAxisSize.min,
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            IconButton(
                              onPressed: () {},
                              icon: Icon(Icons.emoji_emotions_outlined,color:AppColors.primary,),
                            ),
                            IconButton(onPressed: (){}, icon: Icon(Icons.send,color: AppColors.primary,))
                          ],
                        ),
                        filled: true,
                        fillColor: Colors.grey.shade100,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(30),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(30),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(30),
                          borderSide: const BorderSide(
                            color: Color(0xFF00897B),
                            width: 2,
                          ),
                        ),
                      ),
                  
        
                )),
                SizedBox(width: 10,),
                CircleAvatar(
                  backgroundColor: AppColors.secondary,
                  child: Icon(Icons.mic),
                )
              ],
             ),
           )
          ],
        ),
      ),
    );
  }
}
