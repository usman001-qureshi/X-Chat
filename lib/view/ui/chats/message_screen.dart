import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:flutter_keyboard_visibility/flutter_keyboard_visibility.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:loading_animation_widget/loading_animation_widget.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../controller/providers/chat_provider.dart';
import '../../../controller/providers/user_provider.dart';
import '../../../controller/services/chat_services.dart';
import '../../../controller/services/user_services.dart';
import '../../constants/app_colors.dart';
import '../../constants/app_images.dart';

class MessageScreen extends HookConsumerWidget {
  final String receiverName;
  final String receiverId;
  final String receiverImage;

  const MessageScreen({
    super.key,
    required this.receiverId,
    required this.receiverImage,
    required this.receiverName,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ScrollController _scrollController = ScrollController();
    // bool showAttachmentPanel = false;

    final myData = ref.watch(
      userInfoProvider(Supabase.instance.client.auth.currentUser!.id),
    );
    final receiverData = ref.watch(userInfoProvider(receiverId));
    final messageController = useTextEditingController();
    final messageData = ref.watch(messageProvider(receiverId));
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients &&
          messageData.isLoading == false &&
          messageData.value!.isNotEmpty) {
        // _scrollController.jumpTo(_scrollController.position.maxScrollExtent);
        WidgetsBinding.instance.addPostFrameCallback((_) {
          _scrollController.animateTo(
            _scrollController.position.maxScrollExtent,
            duration: const Duration(milliseconds: 300),
            curve: Curves.easeOut,
          );
        });
      }
    });
    useEffect(() {
      ref.refresh(
        userInfoProvider(Supabase.instance.client.auth.currentUser!.id),
      );
      ref.refresh(messageProvider(receiverId));

      return null;
    }, []);

    return Scaffold(
      appBar: AppBar(
        scrolledUnderElevation: 0,
        leading: const Text(""),
        leadingWidth: 0,
        title: InkWell(
          splashColor: Colors.transparent,
          highlightColor: Colors.transparent,
          onTap: () async {
            Navigator.pop(context);
          },
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Icon(Icons.arrow_back_ios, color: AppColors.offWhite),
                  const SizedBox(width: 5),
                  Text(
                    receiverName.split(" ").last,
                    style: GoogleFonts.poppins(
                      color: AppColors.offWhite,
                      fontWeight: FontWeight.w600,
                      fontSize: 21,
                    ),
                  ),
                ],
              ),
              Transform.translate(
                offset: const Offset(8, 0),
                child: PopupMenuButton<String>(
                  icon: const Icon(Icons.more_vert, color: Colors.white),
                  position: PopupMenuPosition.over,
                  padding: EdgeInsets.zero,
                  menuPadding: EdgeInsets.zero,
                  color: AppColors.textFiledBg,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadiusGeometry.circular(5),
                  ),
                  onSelected: (value) async {
                    if (value == 'block') {
                      if (myData.isLoading) {
                        await ref
                            .read(userServicesProvider)
                            .blockUser(receiverId);
                        ref.refresh(
                          userInfoProvider(
                            Supabase.instance.client.auth.currentUser!.id,
                          ),
                        );
                      } else {
                        if (myData.value!.blockedUsers.contains(receiverId)) {
                          await ref
                              .read(userServicesProvider)
                              .unblockUser(receiverId);
                          ref.refresh(
                            userInfoProvider(
                              Supabase.instance.client.auth.currentUser!.id,
                            ),
                          );
                        } else {
                          await ref
                              .read(userServicesProvider)
                              .blockUser(receiverId);
                          ref.refresh(
                            userInfoProvider(
                              Supabase.instance.client.auth.currentUser!.id,
                            ),
                          );
                        }
                      }
                    }
                  },
                  itemBuilder: (BuildContext context) => [
                    PopupMenuItem(
                      value: 'block',
                      child: Text(
                        myData.isLoading
                            ? 'Block'
                            : myData.value!.blockedUsers.contains(receiverId)
                            ? "Unblock"
                            : "Block",
                        style: TextStyle(color: Colors.white),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        centerTitle: false,
        systemOverlayStyle: SystemUiOverlayStyle(
          statusBarBrightness: Brightness.dark,
          statusBarColor: AppColors.textFiledBg,
        ),
        backgroundColor: AppColors.textFiledBg,
      ),
      body: KeyboardVisibilityBuilder(
        builder: (context, isKeyboardVisible) {
          if (isKeyboardVisible && _scrollController.hasClients) {
            Future.delayed(const Duration(milliseconds: 250), () {
              WidgetsBinding.instance.addPostFrameCallback((_) {
                if (_scrollController.hasClients) {
                  _scrollController.animateTo(
                    _scrollController.position.maxScrollExtent,
                    duration: const Duration(milliseconds: 300),
                    curve: Curves.easeOut,
                  );
                }
              });
            });
          }
          return Stack(
            children: [
              messageData.isLoading
                  ? SizedBox(height: double.infinity, width: double.infinity)
                  : messageData.when(
                      data: (messages) {
                        messages.sort((a, b) => a.time.compareTo(b.time));
                        return SizedBox(
                          height: double.infinity,
                          width: double.infinity,
                          child: messages.isNotEmpty
                              ? ListView.builder(
                                  controller: _scrollController,
                                  itemCount:
                                      ref.watch(chatServiceProvider).loading
                                      ? messages.length + 1
                                      : messages.length,
                                  shrinkWrap: true,
                                  scrollDirection: Axis.vertical,
                                  physics: const ScrollPhysics(),
                                  padding: const EdgeInsets.only(
                                    top: 10,
                                    bottom: 90,
                                  ),
                                  itemBuilder: (context, index) {
                                    String formattedTime = "";
                                    String formattedDate = "";
                                    bool showDateSeparator = false;
                                    if (index != messages.length) {
                                      DateTime dateTime =
                                          DateTime.fromMillisecondsSinceEpoch(
                                            messages[index].time,
                                          );
                                      formattedTime = DateFormat(
                                        'hh:mm a',
                                      ).format(dateTime);
                                      formattedDate = DateFormat(
                                        'EEE, dd/MM',
                                      ).format(dateTime);
                                      showDateSeparator =
                                          index == 0 ||
                                          DateFormat(
                                                'yyyy-MM-dd',
                                              ).format(dateTime) !=
                                              DateFormat('yyyy-MM-dd').format(
                                                DateTime.fromMillisecondsSinceEpoch(
                                                  messages[index - 1].time,
                                                ),
                                              );
                                    }
                                    return index == messages.length
                                        ? Padding(
                                            padding: const EdgeInsets.only(
                                              left: 20,
                                              right: 20,
                                              top: 10,
                                              bottom: 10,
                                            ),
                                            child: Row(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              mainAxisAlignment:
                                                  MainAxisAlignment.end,
                                              children: [
                                                Container(
                                                  height: 150,
                                                  width: 150,
                                                  padding: const EdgeInsets.all(
                                                    10,
                                                  ),
                                                  decoration: BoxDecoration(
                                                    borderRadius:
                                                        const BorderRadius.only(
                                                          topRight:
                                                              Radius.circular(
                                                                16,
                                                              ),
                                                          bottomRight:
                                                              Radius.zero,
                                                          topLeft:
                                                              Radius.circular(
                                                                16,
                                                              ),
                                                          bottomLeft:
                                                              Radius.circular(
                                                                16,
                                                              ),
                                                        ),
                                                    color: AppColors.blackBg,
                                                  ),
                                                  child: Center(
                                                    child:
                                                        LoadingAnimationWidget.discreteCircle(
                                                          color: Colors.white,
                                                          size: 30,
                                                        ),
                                                  ),
                                                ),
                                              ],
                                            ),
                                          )
                                        : Column(
                                            children: [
                                              Visibility(
                                                visible: showDateSeparator,
                                                child: Padding(
                                                  padding:
                                                      const EdgeInsets.only(
                                                        left: 20,
                                                        right: 20,
                                                        top: 5,
                                                        bottom: 5,
                                                      ),
                                                  child: Row(
                                                    children: [
                                                      Expanded(
                                                        child: Container(
                                                          height: 1,
                                                          width:
                                                              double.infinity,
                                                          color: AppColors
                                                              .deviderColor,
                                                        ),
                                                      ),
                                                      const SizedBox(width: 10),
                                                      Text(
                                                        formattedDate,
                                                        style: TextStyle(
                                                          color: AppColors
                                                              .lightGrey,
                                                          fontWeight:
                                                              FontWeight.w400,
                                                          fontSize: 12,
                                                        ),
                                                      ),
                                                      const SizedBox(width: 10),
                                                      Expanded(
                                                        child: Container(
                                                          height: 1,
                                                          width:
                                                              double.infinity,
                                                          color: AppColors
                                                              .deviderColor,
                                                        ),
                                                      ),
                                                    ],
                                                  ),
                                                ),
                                              ),
                                              messages[index].senderId ==
                                                      Supabase
                                                          .instance
                                                          .client
                                                          .auth
                                                          .currentUser!
                                                          .id
                                                  ? messages[index].thumbnail !=
                                                            ""
                                                        ? Padding(
                                                            padding:
                                                                const EdgeInsets.only(
                                                                  left: 20,
                                                                  right: 20,
                                                                  top: 10,
                                                                  bottom: 10,
                                                                ),
                                                            child: Row(
                                                              crossAxisAlignment:
                                                                  CrossAxisAlignment
                                                                      .start,
                                                              mainAxisAlignment:
                                                                  MainAxisAlignment
                                                                      .end,
                                                              children: [
                                                                InkWell(
                                                                  splashColor:
                                                                      Colors
                                                                          .transparent,
                                                                  highlightColor:
                                                                      Colors
                                                                          .transparent,
                                                                  onTap: () {},
                                                                  child: Stack(
                                                                    children: [
                                                                      Container(
                                                                        height:
                                                                            messages[index].message.isNotEmpty
                                                                            ? 200
                                                                            : 150,
                                                                        width:
                                                                            150,
                                                                        padding:
                                                                            messages[index].message.isNotEmpty
                                                                            ? const EdgeInsets.only(
                                                                                bottom: 10,
                                                                              )
                                                                            : EdgeInsets.zero,
                                                                        decoration: BoxDecoration(
                                                                          borderRadius: const BorderRadius.only(
                                                                            topRight: Radius.circular(
                                                                              16,
                                                                            ),
                                                                            bottomRight:
                                                                                Radius.zero,
                                                                            topLeft: Radius.circular(
                                                                              16,
                                                                            ),
                                                                            bottomLeft: Radius.circular(
                                                                              16,
                                                                            ),
                                                                          ),
                                                                          color:
                                                                              AppColors.blackBg,
                                                                        ),
                                                                        child:
                                                                            messages[index].message.isNotEmpty
                                                                            ? Column(
                                                                                mainAxisAlignment: MainAxisAlignment.start,
                                                                                crossAxisAlignment: CrossAxisAlignment.start,
                                                                                children: [
                                                                                  ClipRRect(
                                                                                    borderRadius: BorderRadius.circular(
                                                                                      16,
                                                                                    ),
                                                                                    child: Image.network(
                                                                                      messages[index].thumbnail,
                                                                                      height: 150,
                                                                                      width: 150,
                                                                                      fit: BoxFit.cover,
                                                                                    ),
                                                                                  ),
                                                                                  Padding(
                                                                                    padding: const EdgeInsets.all(
                                                                                      3.0,
                                                                                    ),
                                                                                    child: Text(
                                                                                      messages[index].message,
                                                                                      style: GoogleFonts.poppins(
                                                                                        color: Colors.white,
                                                                                        fontWeight: FontWeight.w400,
                                                                                        fontSize: 14,
                                                                                      ),
                                                                                    ),
                                                                                  ),
                                                                                ],
                                                                              )
                                                                            : ClipRRect(
                                                                                borderRadius: BorderRadius.circular(
                                                                                  16,
                                                                                ),
                                                                                child: Image.network(
                                                                                  messages[index].thumbnail,
                                                                                  height: 150,
                                                                                  width: 150,
                                                                                  fit: BoxFit.cover,
                                                                                ),
                                                                              ),
                                                                      ),
                                                                    ],
                                                                  ),
                                                                ),
                                                              ],
                                                            ),
                                                          )
                                                        : Padding(
                                                            padding:
                                                                const EdgeInsets.only(
                                                                  left: 20,
                                                                  right: 20,
                                                                  top: 10,
                                                                  bottom: 10,
                                                                ),
                                                            child: Row(
                                                              crossAxisAlignment:
                                                                  CrossAxisAlignment
                                                                      .start,
                                                              mainAxisAlignment:
                                                                  MainAxisAlignment
                                                                      .end,
                                                              children: [
                                                                Container(
                                                                  constraints: BoxConstraints(
                                                                    maxWidth:
                                                                        MediaQuery.sizeOf(
                                                                          context,
                                                                        ).width /
                                                                        1.5,
                                                                  ),
                                                                  padding:
                                                                      const EdgeInsets.all(
                                                                        10,
                                                                      ),
                                                                  decoration: BoxDecoration(
                                                                    borderRadius: const BorderRadius.only(
                                                                      topRight:
                                                                          Radius.circular(
                                                                            16,
                                                                          ),
                                                                      bottomRight:
                                                                          Radius
                                                                              .zero,
                                                                      topLeft:
                                                                          Radius.circular(
                                                                            16,
                                                                          ),
                                                                      bottomLeft:
                                                                          Radius.circular(
                                                                            16,
                                                                          ),
                                                                    ),
                                                                    color: AppColors
                                                                        .purple,
                                                                  ),
                                                                  child: Column(
                                                                    mainAxisAlignment:
                                                                        MainAxisAlignment
                                                                            .start,
                                                                    crossAxisAlignment:
                                                                        CrossAxisAlignment
                                                                            .start,
                                                                    children: [
                                                                      Align(
                                                                        alignment:
                                                                            Alignment.topLeft,
                                                                        widthFactor:
                                                                            1,
                                                                        child: Text(
                                                                          messages[index]
                                                                              .message,
                                                                          style: GoogleFonts.poppins(
                                                                            // fontFamily: AppFonts
                                                                            //     .montserrat,
                                                                            color:
                                                                                Colors.white,
                                                                            fontWeight:
                                                                                FontWeight.w400,
                                                                            fontSize:
                                                                                14,
                                                                          ),
                                                                        ),
                                                                      ),
                                                                      const SizedBox(
                                                                        height:
                                                                            2,
                                                                      ),
                                                                      Align(
                                                                        alignment:
                                                                            Alignment.bottomRight,
                                                                        widthFactor:
                                                                            1,
                                                                        child: Text(
                                                                          formattedTime,
                                                                          style: GoogleFonts.poppins(
                                                                            // fontFamily: AppFonts
                                                                            //     .montserrat,
                                                                            color:
                                                                                Colors.white,
                                                                            fontWeight:
                                                                                FontWeight.w400,
                                                                            fontSize:
                                                                                10,
                                                                          ),
                                                                        ),
                                                                      ),
                                                                    ],
                                                                  ),
                                                                ),
                                                              ],
                                                            ),
                                                          )
                                                  : messages[index].thumbnail !=
                                                        ""
                                                  ? Padding(
                                                      padding:
                                                          const EdgeInsets.only(
                                                            left: 20,
                                                            right: 20,
                                                            top: 10,
                                                            bottom: 10,
                                                          ),
                                                      child: Row(
                                                        mainAxisAlignment:
                                                            MainAxisAlignment
                                                                .start,
                                                        crossAxisAlignment:
                                                            CrossAxisAlignment
                                                                .start,
                                                        children: [
                                                          InkWell(
                                                            splashColor: Colors
                                                                .transparent,
                                                            highlightColor:
                                                                Colors
                                                                    .transparent,
                                                            onTap: () {},
                                                            child: Stack(
                                                              children: [
                                                                Container(
                                                                  height:
                                                                      messages[index]
                                                                          .message
                                                                          .isNotEmpty
                                                                      ? 200
                                                                      : 150,
                                                                  width: 150,
                                                                  padding:
                                                                      messages[index]
                                                                          .message
                                                                          .isNotEmpty
                                                                      ? const EdgeInsets.only(
                                                                          bottom:
                                                                              10,
                                                                        )
                                                                      : EdgeInsets
                                                                            .zero,
                                                                  decoration: BoxDecoration(
                                                                    borderRadius: const BorderRadius.only(
                                                                      topRight:
                                                                          Radius.circular(
                                                                            16,
                                                                          ),
                                                                      bottomRight:
                                                                          Radius
                                                                              .zero,
                                                                      topLeft:
                                                                          Radius.circular(
                                                                            16,
                                                                          ),
                                                                      bottomLeft:
                                                                          Radius.circular(
                                                                            16,
                                                                          ),
                                                                    ),
                                                                    color: AppColors
                                                                        .blackBg,
                                                                  ),
                                                                  child:
                                                                      messages[index]
                                                                          .message
                                                                          .isNotEmpty
                                                                      ? Column(
                                                                          mainAxisAlignment:
                                                                              MainAxisAlignment.start,
                                                                          crossAxisAlignment:
                                                                              CrossAxisAlignment.start,
                                                                          children: [
                                                                            ClipRRect(
                                                                              borderRadius: BorderRadius.circular(
                                                                                16,
                                                                              ),
                                                                              child: Image.network(
                                                                                messages[index].thumbnail,
                                                                                height: 150,
                                                                                width: 150,
                                                                                fit: BoxFit.cover,
                                                                              ),
                                                                            ),
                                                                            Padding(
                                                                              padding: const EdgeInsets.all(
                                                                                3.0,
                                                                              ),
                                                                              child: Text(
                                                                                messages[index].message,
                                                                                style: GoogleFonts.poppins(
                                                                                  color: Colors.white,
                                                                                  fontWeight: FontWeight.w400,
                                                                                  fontSize: 14,
                                                                                ),
                                                                              ),
                                                                            ),
                                                                          ],
                                                                        )
                                                                      : ClipRRect(
                                                                          borderRadius: BorderRadius.circular(
                                                                            16,
                                                                          ),
                                                                          child: Image.network(
                                                                            messages[index].thumbnail,
                                                                            height:
                                                                                150,
                                                                            width:
                                                                                150,
                                                                            fit:
                                                                                BoxFit.cover,
                                                                          ),
                                                                        ),
                                                                ),
                                                              ],
                                                            ),
                                                          ),
                                                        ],
                                                      ),
                                                    )
                                                  : Padding(
                                                      padding:
                                                          const EdgeInsets.only(
                                                            left: 20,
                                                            right: 20,
                                                            top: 10,
                                                            bottom: 10,
                                                          ),
                                                      child: Row(
                                                        mainAxisAlignment:
                                                            MainAxisAlignment
                                                                .start,
                                                        crossAxisAlignment:
                                                            CrossAxisAlignment
                                                                .start,
                                                        children: [
                                                          Container(
                                                            constraints:
                                                                BoxConstraints(
                                                                  maxWidth:
                                                                      MediaQuery.sizeOf(
                                                                        context,
                                                                      ).width /
                                                                      1.5,
                                                                ),
                                                            padding:
                                                                const EdgeInsets.all(
                                                                  10,
                                                                ),
                                                            decoration: BoxDecoration(
                                                              borderRadius: const BorderRadius.only(
                                                                topRight:
                                                                    Radius.circular(
                                                                      16,
                                                                    ),
                                                                bottomRight:
                                                                    Radius.circular(
                                                                      16,
                                                                    ),
                                                                topLeft:
                                                                    Radius.circular(
                                                                      16,
                                                                    ),
                                                                bottomLeft:
                                                                    Radius.zero,
                                                              ),
                                                              color: AppColors
                                                                  .textFiledBg,
                                                            ),
                                                            child: Column(
                                                              mainAxisAlignment:
                                                                  MainAxisAlignment
                                                                      .start,
                                                              crossAxisAlignment:
                                                                  CrossAxisAlignment
                                                                      .start,
                                                              children: [
                                                                Align(
                                                                  alignment:
                                                                      Alignment
                                                                          .topLeft,
                                                                  widthFactor:
                                                                      1,
                                                                  child: Text(
                                                                    messages[index]
                                                                        .message,
                                                                    style: GoogleFonts.poppins(
                                                                      color: AppColors
                                                                          .offWhite,
                                                                      fontWeight:
                                                                          FontWeight
                                                                              .w400,
                                                                      fontSize:
                                                                          14,
                                                                    ),
                                                                  ),
                                                                ),
                                                                const SizedBox(
                                                                  height: 2,
                                                                ),
                                                                Align(
                                                                  alignment:
                                                                      Alignment
                                                                          .bottomLeft,
                                                                  widthFactor:
                                                                      1,
                                                                  child: Text(
                                                                    formattedTime,
                                                                    textAlign:
                                                                        TextAlign
                                                                            .end,
                                                                    style: GoogleFonts.poppins(
                                                                      color: AppColors
                                                                          .offWhite,
                                                                      fontWeight:
                                                                          FontWeight
                                                                              .w400,
                                                                      fontSize:
                                                                          10,
                                                                    ),
                                                                  ),
                                                                ),
                                                              ],
                                                            ),
                                                          ),
                                                        ],
                                                      ),
                                                    ),
                                            ],
                                          );
                                  },
                                )
                              : Center(
                                  child: Text(
                                    "🚀 Break the silence — send your first message!",
                                    style: TextStyle(
                                      color: Colors.white.withOpacity(0.50),
                                    ),
                                  ),
                                ),
                        );
                      },
                      error: (error, stacktrace) {
                        return Text("error ${error.toString()}");
                      },
                      loading: () {
                        return Center(
                          child: LoadingAnimationWidget.hexagonDots(
                            color: AppColors.offWhite,
                            size: 30,
                          ),
                        );
                      },
                    ),
              myData.isLoading || receiverData.isLoading
                  ? SizedBox()
                  : myData.value!.blockedUsers.contains(receiverId) ||
                        receiverData.value!.blockedUsers.contains(
                          Supabase.instance.client.auth.currentUser!.id,
                        )
                  ? Positioned(
                      right: 0,
                      left: 0,
                      bottom: 0,
                      child: Container(
                        height: 45,
                        width: double.infinity,
                        color: Colors.grey,
                        child: Center(
                          child: Text(
                            "You can’t reply to this conversation.",
                            style: GoogleFonts.poppins(
                              color: Colors.white,
                              fontWeight: FontWeight.w600,
                              fontSize: 14,
                            ),
                          ),
                        ),
                      ),
                    )
                  : Positioned(
                      bottom: 0,
                      left: 0,
                      right: 0,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 15,
                          vertical: 10,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.textFiledBg,
                          border: Border(
                            top: BorderSide(color: AppColors.offWhite),
                          ),
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: ConstrainedBox(
                                constraints: const BoxConstraints(
                                  maxHeight: 120, // limit height to ~4 lines
                                ),
                                child: Scrollbar(
                                  child: TextField(
                                    controller: messageController,
                                    keyboardType: TextInputType.multiline,
                                    minLines: 1,
                                    maxLines: null,
                                    style: TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w400,
                                      color: AppColors.offWhite,
                                    ),
                                    decoration: InputDecoration(
                                      hintText: "Write your message here",
                                      hintStyle: TextStyle(
                                        fontSize: 14,
                                        fontWeight: FontWeight.w400,
                                        color: AppColors.hintText,
                                      ),
                                      contentPadding:
                                          const EdgeInsets.symmetric(
                                            vertical: 10,
                                            horizontal: 10,
                                          ),
                                      filled: true,
                                      fillColor: AppColors.textFiledBg,
                                      enabledBorder: OutlineInputBorder(
                                        borderSide: BorderSide(
                                          color: AppColors.offWhite,
                                        ),
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                      focusedBorder: OutlineInputBorder(
                                        borderSide: BorderSide(
                                          color: AppColors.offWhite,
                                        ),
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 10),
                            InkWell(
                              onTap: () async {
                                if (messageController.text.isNotEmpty) {
                                  String message = messageController.text;
                                  messageController.clear();
                                  await ref
                                      .read(chatServiceProvider)
                                      .sendOneToOneMessage(
                                        receiverId: receiverId,
                                        receiverName: receiverName,
                                        receiverImage: receiverImage,
                                        message: message,
                                        myName: myData.isLoading
                                            ? ""
                                            : "${myData.value!.name}",
                                        myImage: myData.isLoading
                                            ? ""
                                            : myData.value!.image,
                                      );
                                }
                              },
                              child: Padding(
                                padding: const EdgeInsets.all(6.0),
                                child: SvgPicture.asset(AppImages.sendIcon),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
            ],
          );
        },
      ),
    );
  }
}
